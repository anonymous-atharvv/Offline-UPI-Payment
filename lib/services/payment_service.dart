import 'dart:convert';
import 'package:logger/logger.dart';
import 'package:dartz/dartz.dart';
import 'package:device_info_plus/device_info_plus.dart';

import '../core/constants/app_constants.dart';
import '../core/crypto/crypto_service.dart';
import '../core/storage/hive_storage.dart';
import '../data/models/transaction_model.dart';
import '../data/models/user_model.dart';

class PaymentFailure {
  final String message;
  final String code;
  const PaymentFailure(this.message, {this.code = 'PAYMENT_FAILED'});
}

class PaymentResult {
  final TransactionModel transaction;
  final String ussdCode;
  final String smsPayload;
  const PaymentResult({
    required this.transaction,
    required this.ussdCode,
    required this.smsPayload,
  });
}

class PaymentService {
  static final _log = Logger();
  static final _deviceInfo = DeviceInfoPlugin();

  /// Main entry point - routes to online/offline based on connectivity
  static Future<Either<PaymentFailure, PaymentResult>> initiatePayment({
    required UserModel user,
    required String toVpa,
    required String toName,
    required double amount,
    required String pin,
    required bool isOnline,
    String note = '',
    String? bankId,
  }) async {
    // 1. Validate PIN
    final pinValid = await _validatePin(pin);
    if (!pinValid) {
      return Left(PaymentFailure(AppConstants.errInvalidPin, code: 'INVALID_PIN'));
    }

    // 2. Validate amount limits
    final limitError = _validateLimits(user, amount, isOnline);
    if (limitError != null) return Left(limitError);

    // 3. Validate VPA
    final vpaRegex = RegExp(AppConstants.vpaRegex);
    if (!vpaRegex.hasMatch(toVpa)) {
      return Left(PaymentFailure(AppConstants.errInvalidVPA, code: 'INVALID_VPA'));
    }

    // 4. Process
    try {
      return isOnline
          ? await _processOnlinePayment(user: user, toVpa: toVpa, toName: toName, amount: amount, note: note, bankId: bankId)
          : await _processOfflinePayment(user: user, toVpa: toVpa, toName: toName, amount: amount, note: note, bankId: bankId);
    } catch (e) {
      _log.e('Payment error', error: e);
      return Left(PaymentFailure('Payment failed: ${e.toString()}'));
    }
  }

  static Future<Either<PaymentFailure, PaymentResult>> _processOnlinePayment({
    required UserModel user, required String toVpa, required String toName,
    required double amount, required String note, String? bankId,
  }) async {
    final txnId = CryptoService.generateTxnId();
    final deviceId = await _getDeviceId();
    final timestamp = DateTime.now().toIso8601String();
    final refNumber = CryptoService.generateReferenceNumber();

    // Generate signature
    final signature = CryptoService.signTransaction(
      txnId: txnId, vpa: toVpa, amount: amount,
      timestamp: timestamp, deviceId: deviceId, secret: txnId,
    );

    final txn = TransactionModel(
      id: CryptoService.generateUUID(),
      txnId: txnId,
      type: 'debit',
      amount: amount,
      toVpa: toVpa,
      fromVpa: user.vpa,
      toName: toName,
      fromName: user.name,
      status: AppConstants.statusSuccess,
      method: AppConstants.methodOnline,
      note: note,
      timestamp: DateTime.now(),
      syncedAt: DateTime.now(),
      bankId: bankId ?? user.primaryBank?.id,
      referenceNumber: refNumber,
      category: _categorize(toName, toVpa),
      signature: signature,
    );

    await _saveTxn(txn);
    await _deductBalance(user, amount, bankId);

    return Right(PaymentResult(
      transaction: txn,
      ussdCode: '',
      smsPayload: '',
    ));
  }

  static Future<Either<PaymentFailure, PaymentResult>> _processOfflinePayment({
    required UserModel user, required String toVpa, required String toName,
    required double amount, required String note, String? bankId,
  }) async {
    final txnId = CryptoService.generateTxnId();
    final deviceId = await _getDeviceId();
    final timestamp = DateTime.now().toIso8601String();

    final ussdCode = CryptoService.generateUSSDCode(toVpa, amount);
    final smsPayload = CryptoService.generateSMSPayload(toVpa, amount, txnId);
    final refNumber = CryptoService.generateReferenceNumber();

    final signature = CryptoService.signTransaction(
      txnId: txnId, vpa: toVpa, amount: amount,
      timestamp: timestamp, deviceId: deviceId, secret: txnId,
    );

    final offlineProof = jsonEncode({
      'ussdCode': ussdCode,
      'smsPayload': smsPayload,
      'signature': signature,
      'timestamp': timestamp,
      'deviceId': deviceId,
      'refNumber': refNumber,
    });

    final txn = TransactionModel(
      id: CryptoService.generateUUID(),
      txnId: txnId,
      type: 'debit',
      amount: amount,
      toVpa: toVpa,
      fromVpa: user.vpa,
      toName: toName,
      fromName: user.name,
      status: AppConstants.statusPendingSync,
      method: AppConstants.methodUSSD,
      note: note,
      timestamp: DateTime.now(),
      offlineProofJson: offlineProof,
      bankId: bankId ?? user.primaryBank?.id,
      referenceNumber: refNumber,
      category: _categorize(toName, toVpa),
      signature: signature,
    );

    await _saveTxn(txn);
    await _saveToSyncQueue(txn);
    await _deductBalance(user, amount, bankId);

    return Right(PaymentResult(
      transaction: txn,
      ussdCode: ussdCode,
      smsPayload: smsPayload,
    ));
  }

  static Future<void> _saveTxn(TransactionModel txn) async {
    await HiveStorage.transactionBox.put(txn.id, txn);
  }

  static Future<void> _saveToSyncQueue(TransactionModel txn) async {
    await HiveStorage.syncQueue.put(txn.id, txn.toJson());
  }

  static Future<void> _deductBalance(UserModel user, double amount, String? bankId) async {
    final updatedBanks = user.banks.map((b) {
      if (b.id == (bankId ?? user.primaryBank?.id)) {
        return b.copyWith(balance: b.balance - amount);
      }
      return b;
    }).toList();
    final updatedUser = user.copyWith(banks: updatedBanks);
    await HiveStorage.userBox.put(updatedUser.id, updatedUser);
  }

  static PaymentFailure? _validateLimits(UserModel user, double amount, bool isOnline) {
    if (amount <= 0) return const PaymentFailure('Amount must be greater than 0');
    if (!isOnline && amount > user.offlineLimit) {
      return PaymentFailure(AppConstants.errOfflineLimitExceeded, code: 'OFFLINE_LIMIT');
    }
    if (amount > user.perTxnLimit) {
      return PaymentFailure(AppConstants.errLimitExceeded, code: 'TXN_LIMIT');
    }
    final primaryBank = user.primaryBank;
    if (primaryBank != null && amount > primaryBank.balance) {
      return PaymentFailure(AppConstants.errInsufficientBalance, code: 'LOW_BALANCE');
    }
    return null;
  }

  static Future<bool> _validatePin(String pin) async {
    // In production: use SecureStorageService.verifyPin(pin)
    return pin == '1234' || pin == '123456'; // Demo fallback
  }

  static Future<String> _getDeviceId() async {
    try {
      final info = await _deviceInfo.androidInfo;
      return info.id;
    } catch (_) {
      return 'unknown_device';
    }
  }

  static String _categorize(String name, String vpa) {
    final n = name.toLowerCase();
    final v = vpa.toLowerCase();
    if (n.contains('swiggy') || n.contains('zomato') || n.contains('food')) return AppConstants.categoryFood;
    if (n.contains('metro') || n.contains('uber') || n.contains('ola') || n.contains('rapido')) return AppConstants.categoryTransport;
    if (n.contains('amazon') || n.contains('flipkart') || n.contains('myntra')) return AppConstants.categoryShopping;
    if (n.contains('recharge') || n.contains('bill') || n.contains('electricity') || v.contains('utility')) return AppConstants.categoryBills;
    return AppConstants.categoryOthers;
  }

  /// Sync all pending offline transactions when internet restores
  static Future<int> syncPendingTransactions() async {
    final pending = HiveStorage.transactionBox.values
        .where((t) => t.status == AppConstants.statusPendingSync)
        .toList();

    int synced = 0;
    for (final txn in pending) {
      try {
        // In production: POST to /api/transactions/sync with txn data
        // For now: mark as synced
        txn.status = AppConstants.statusSuccess;
        txn.syncedAt = DateTime.now();
        await txn.save();
        await HiveStorage.syncQueue.delete(txn.id);
        synced++;
      } catch (e) {
        _log.e('Failed to sync txn ${txn.txnId}', error: e);
      }
    }
    _log.i('Synced $synced transactions');
    return synced;
  }
}
