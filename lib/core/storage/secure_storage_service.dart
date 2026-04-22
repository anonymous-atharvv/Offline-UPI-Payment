import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:logger/logger.dart';

import '../constants/app_constants.dart';
import '../crypto/crypto_service.dart';

class SecureStorageService {
  SecureStorageService._();

  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
      keyCipherAlgorithm: KeyCipherAlgorithm.RSA_ECB_OAEPwithSHA_256andMGF1Padding,
      storageCipherAlgorithm: StorageCipherAlgorithm.AES_GCM_NoPadding,
    ),
    iOptions: IOSOptions(
      groupId: 'group.com.payzap.app',
      accountName: 'PayZapVault',
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );

  static final _log = Logger();

  // ── PIN ──────────────────────────────────────────────────

  static Future<void> savePin(String pin) async {
    final salt = CryptoService.generateSalt();
    final hash = CryptoService.hashPin(pin, salt);
    await _storage.write(key: AppConstants.saltKey, value: salt);
    await _storage.write(key: AppConstants.pinKey, value: hash);
    _log.i('PIN saved securely');
  }

  static Future<bool> verifyPin(String pin) async {
    try {
      final salt = await _storage.read(key: AppConstants.saltKey);
      final storedHash = await _storage.read(key: AppConstants.pinKey);
      if (salt == null || storedHash == null) return false;
      return CryptoService.verifyPin(pin, salt, storedHash);
    } catch (e) {
      _log.e('PIN verification error', error: e);
      return false;
    }
  }

  static Future<bool> hasPin() async {
    final hash = await _storage.read(key: AppConstants.pinKey);
    return hash != null && hash.isNotEmpty;
  }

  // ── ENCRYPTION KEY ────────────────────────────────────────

  static Future<String> getOrCreateEncryptionKey() async {
    var key = await _storage.read(key: AppConstants.encryptionKeyKey);
    if (key == null || key.isEmpty) {
      key = CryptoService.generateEncryptionKey();
      await _storage.write(key: AppConstants.encryptionKeyKey, value: key);
      _log.i('New encryption key generated and stored');
    }
    return key;
  }

  // ── DEVICE ID ─────────────────────────────────────────────

  static Future<String> getOrCreateDeviceId() async {
    var id = await _storage.read(key: AppConstants.deviceIdKey);
    if (id == null || id.isEmpty) {
      id = CryptoService.generateUUID();
      await _storage.write(key: AppConstants.deviceIdKey, value: id);
    }
    return id;
  }

  // ── BIOMETRIC ─────────────────────────────────────────────

  static Future<void> setBiometricEnabled(bool enabled) async {
    await _storage.write(
      key: AppConstants.biometricEnabledKey,
      value: enabled.toString(),
    );
  }

  static Future<bool> isBiometricEnabled() async {
    final val = await _storage.read(key: AppConstants.biometricEnabledKey);
    return val == 'true';
  }

  // ── WIPE ──────────────────────────────────────────────────

  static Future<void> wipeAll() async {
    await _storage.deleteAll();
    _log.w('All secure storage wiped');
  }
}
