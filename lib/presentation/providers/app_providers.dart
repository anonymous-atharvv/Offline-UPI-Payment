import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

import '../../core/constants/app_constants.dart';
import '../../core/storage/hive_storage.dart';
import '../../data/models/user_model.dart';
import '../../data/models/transaction_model.dart';
import '../../data/models/contact_model.dart';
import '../../data/models/bank_model.dart';
import '../../core/crypto/crypto_service.dart';
import '../../services/payment_service.dart';

// ── CONNECTIVITY ─────────────────────────────────────────────
final connectivityProvider = StreamProvider<bool>((ref) {
  return Connectivity().onConnectivityChanged.map(
    (results) => !results.contains(ConnectivityResult.none),
  );
});

final isOnlineProvider = Provider<bool>((ref) {
  return ref.watch(connectivityProvider).maybeWhen(
    data: (v) => v,
    orElse: () => true,
  );
});

// ── USER ─────────────────────────────────────────────────────
final userProvider = StateNotifierProvider<UserNotifier, UserModel?>((ref) {
  return UserNotifier();
});

class UserNotifier extends StateNotifier<UserModel?> {
  UserNotifier() : super(null) { _load(); }

  void _load() {
    final box = HiveStorage.userBox;
    if (box.isNotEmpty) {
      state = box.values.first;
    } else {
      state = _createDemoUser();
      box.put(state!.id, state!);
    }
  }

  UserModel _createDemoUser() {
    final banks = [
      BankModel(id: 'b1', name: 'HDFC Bank', maskedAccountNo: '****4521', ifsc: 'HDFC0001234', balance: 45230.50, isPrimary: true, colorValue: 0xFF003087, bankCode: 'HDFC', lastSynced: DateTime.now()),
      BankModel(id: 'b2', name: 'State Bank of India', maskedAccountNo: '****8834', ifsc: 'SBIN0001234', balance: 12450.00, colorValue: 0xFF22409A, bankCode: 'SBI', lastSynced: DateTime.now()),
      BankModel(id: 'b3', name: 'ICICI Bank', maskedAccountNo: '****2211', ifsc: 'ICIC0001234', balance: 8900.75, colorValue: 0xFFF58220, bankCode: 'ICICI', lastSynced: DateTime.now()),
    ];
    return UserModel(
      id: CryptoService.generateUUID(), name: 'Arjun Sharma',
      phone: '9876543210', vpa: 'arjun.sharma@upi',
      banks: banks, kycLevel: 'FULL', isOnboarded: true,
      createdAt: DateTime.now(),
    );
  }

  void updateUser(UserModel user) {
    state = user;
    HiveStorage.userBox.put(user.id, user);
  }

  void deductBalance(double amount, String? bankId) {
    if (state == null) return;
    final updatedBanks = state!.banks.map((b) {
      if (b.id == (bankId ?? state!.primaryBank?.id)) {
        return b.copyWith(balance: b.balance - amount);
      }
      return b;
    }).toList();
    updateUser(state!.copyWith(banks: updatedBanks));
  }

  void setPrimaryBank(String bankId) {
    if (state == null) return;
    final updatedBanks = state!.banks.map((b) => b.copyWith(isPrimary: b.id == bankId)).toList();
    updateUser(state!.copyWith(banks: updatedBanks));
  }
}

// ── TRANSACTIONS ──────────────────────────────────────────────
final transactionsProvider = StateNotifierProvider<TransactionsNotifier, List<TransactionModel>>((ref) {
  return TransactionsNotifier();
});

class TransactionsNotifier extends StateNotifier<List<TransactionModel>> {
  TransactionsNotifier() : super([]) { _load(); }

  void _load() {
    final txns = HiveStorage.transactionBox.values.toList();
    txns.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    if (txns.isEmpty) {
      final demos = _demoTransactions();
      for (final t in demos) HiveStorage.transactionBox.put(t.id, t);
      state = demos;
    } else {
      state = txns;
    }
  }

  List<TransactionModel> _demoTransactions() {
    final now = DateTime.now();
    return [
      TransactionModel(id: 't1', txnId: 'TXN001DEMO', type: 'credit', amount: 5000, toVpa: 'arjun.sharma@upi', fromVpa: 'priya.mehta@oksbi', toName: 'Arjun Sharma', fromName: 'Priya Mehta', status: 'SUCCESS', method: 'ONLINE', note: 'Rent share', timestamp: now.subtract(const Duration(hours: 2)), signature: 'demo', category: 'Others'),
      TransactionModel(id: 't2', txnId: 'TXN002DEMO', type: 'debit', amount: 349, toVpa: 'swiggy@icici', fromVpa: 'arjun.sharma@upi', toName: 'Swiggy Food', fromName: 'Arjun Sharma', status: 'SUCCESS', method: 'OFFLINE_USSD', note: 'Dinner', timestamp: now.subtract(const Duration(hours: 5)), signature: 'demo', category: 'Food & Dining'),
      TransactionModel(id: 't3', txnId: 'TXN003DEMO', type: 'debit', amount: 1200, toVpa: 'rahuldev@paytm', fromVpa: 'arjun.sharma@upi', toName: 'Rahul Dev', fromName: 'Arjun Sharma', status: 'SUCCESS', method: 'ONLINE', note: 'Movie tickets', timestamp: now.subtract(const Duration(days: 1)), signature: 'demo', category: 'Others'),
      TransactionModel(id: 't4', txnId: 'TXN004DEMO', type: 'debit', amount: 89, toVpa: 'metro@sbi', fromVpa: 'arjun.sharma@upi', toName: 'Metro Rail', fromName: 'Arjun Sharma', status: 'PENDING_SYNC', method: 'OFFLINE_USSD', note: 'Card recharge', timestamp: now.subtract(const Duration(days: 2)), signature: 'demo', category: 'Transport'),
      TransactionModel(id: 't5', txnId: 'TXN005DEMO', type: 'credit', amount: 2500, toVpa: 'arjun.sharma@upi', fromVpa: 'anjali@ybl', toName: 'Arjun Sharma', fromName: 'Anjali Singh', status: 'SUCCESS', method: 'ONLINE', note: 'Books', timestamp: now.subtract(const Duration(days: 3)), signature: 'demo', category: 'Shopping'),
    ];
  }

  void addTransaction(TransactionModel txn) {
    HiveStorage.transactionBox.put(txn.id, txn);
    state = [txn, ...state];
  }

  void syncAll() {
    final updated = state.map((t) {
      if (t.status == AppConstants.statusPendingSync) {
        t.status = AppConstants.statusSuccess;
        t.syncedAt = DateTime.now();
        t.save();
        HiveStorage.syncQueue.delete(t.id);
        return t;
      }
      return t;
    }).toList();
    state = [...updated];
  }

  List<TransactionModel> get pending => state.where((t) => t.isPendingSync).toList();
}

// ── CONTACTS ─────────────────────────────────────────────────
final contactsProvider = StateNotifierProvider<ContactsNotifier, List<ContactModel>>((ref) {
  return ContactsNotifier();
});

class ContactsNotifier extends StateNotifier<List<ContactModel>> {
  ContactsNotifier() : super([]) { _load(); }

  void _load() {
    final contacts = HiveStorage.contactBox.values.toList();
    if (contacts.isEmpty) {
      final demos = _demoContacts();
      for (final c in demos) HiveStorage.contactBox.put(c.id, c);
      state = demos;
    } else {
      state = contacts;
    }
  }

  List<ContactModel> _demoContacts() {
    final now = DateTime.now();
    return [
      ContactModel(id: 'c1', name: 'Priya Mehta', vpa: 'priya.mehta@oksbi', phone: '9812345678', isFavorite: true, colorValue: 0xFFFF6B6B, addedAt: now),
      ContactModel(id: 'c2', name: 'Rahul Dev', vpa: 'rahuldev@paytm', phone: '9823456789', isFavorite: true, colorValue: 0xFF4ECDC4, addedAt: now),
      ContactModel(id: 'c3', name: 'Swiggy Food', vpa: 'swiggy@icici', isMerchant: true, colorValue: 0xFFFC8019, addedAt: now),
      ContactModel(id: 'c4', name: 'Amazon Pay', vpa: 'amazon@apl', isMerchant: true, colorValue: 0xFFFF9900, addedAt: now),
      ContactModel(id: 'c5', name: 'Anjali Singh', vpa: 'anjali@ybl', phone: '9845678901', colorValue: 0xFFA78BFA, addedAt: now),
      ContactModel(id: 'c6', name: 'Metro Rail', vpa: 'metro@sbi', isMerchant: true, colorValue: 0xFF06B6D4, addedAt: now),
    ];
  }

  void addContact(ContactModel contact) {
    HiveStorage.contactBox.put(contact.id, contact);
    state = [...state, contact];
  }

  void toggleFavorite(String id) {
    final updated = state.map((c) {
      if (c.id == id) {
        final updated = c.copyWith(isFavorite: !c.isFavorite);
        HiveStorage.contactBox.put(c.id, updated);
        return updated;
      }
      return c;
    }).toList();
    state = updated;
  }

  void deleteContact(String id) {
    HiveStorage.contactBox.delete(id);
    state = state.where((c) => c.id != id).toList();
  }

  List<ContactModel> get favorites => state.where((c) => c.isFavorite).toList();
  List<ContactModel> get merchants => state.where((c) => c.isMerchant).toList();
}

// ── SELECTED BANK ─────────────────────────────────────────────
final selectedBankProvider = StateProvider<String?>((ref) => null);

// ── PENDING SYNC COUNT ────────────────────────────────────────
final pendingSyncCountProvider = Provider<int>((ref) {
  return ref.watch(transactionsProvider).where((t) => t.isPendingSync).length;
});
