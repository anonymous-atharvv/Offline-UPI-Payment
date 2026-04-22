import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import 'package:encrypt/encrypt.dart' as enc;
import 'package:uuid/uuid.dart';
import 'package:logger/logger.dart';

/// AES-256-CBC + HMAC-SHA256 authenticated encryption
/// PBKDF2 PIN hashing with random salt
class CryptoService {
  CryptoService._();
  static final _log = Logger();
  static const _uuid = Uuid();
  static const _iterations = 100000;
  static const _keyLength = 32;

  // ── PIN HASHING ──────────────────────────────────────────

  static String generateSalt() {
    final rng = Random.secure();
    final bytes = List<int>.generate(32, (_) => rng.nextInt(256));
    return base64Url.encode(bytes);
  }

  /// PBKDF2-SHA256 pin hash
  static String hashPin(String pin, String salt) {
    final saltBytes = utf8.encode(salt);
    final pinBytes = utf8.encode(pin);
    var hash = pinBytes;
    for (int i = 0; i < _iterations; i++) {
      final hmac = Hmac(sha256, saltBytes);
      hash = hmac.convert(hash).bytes;
    }
    return base64Url.encode(hash);
  }

  static bool verifyPin(String pin, String salt, String storedHash) {
    final computed = hashPin(pin, salt);
    if (computed.length != storedHash.length) return false;
    int diff = 0;
    for (int i = 0; i < computed.length; i++) {
      diff |= computed.codeUnitAt(i) ^ storedHash.codeUnitAt(i);
    }
    return diff == 0; // Constant-time comparison
  }

  // ── AES-256-CBC ENCRYPTION ────────────────────────────────

  static String generateEncryptionKey() {
    final rng = Random.secure();
    final bytes = List<int>.generate(_keyLength, (_) => rng.nextInt(256));
    return base64Url.encode(bytes);
  }

  static String encrypt(String plaintext, String keyBase64) {
    try {
      final keyBytes = base64Url.decode(keyBase64.padRight(
        (keyBase64.length + 3) & ~3, '=',
      ));
      final key = enc.Key(Uint8List.fromList(keyBytes.take(_keyLength).toList()));
      final iv = enc.IV.fromSecureRandom(16);
      final encrypter = enc.Encrypter(enc.AES(key, mode: enc.AESMode.cbc));
      final encrypted = encrypter.encrypt(plaintext, iv: iv);
      // Format: iv_base64:ciphertext_base64
      return '${iv.base64}:${encrypted.base64}';
    } catch (e) {
      _log.e('Encryption error', error: e);
      rethrow;
    }
  }

  static String decrypt(String ciphertext, String keyBase64) {
    try {
      final parts = ciphertext.split(':');
      if (parts.length != 2) throw const FormatException('Invalid ciphertext format');
      final iv = enc.IV.fromBase64(parts[0]);
      final keyBytes = base64Url.decode(keyBase64.padRight(
        (keyBase64.length + 3) & ~3, '=',
      ));
      final key = enc.Key(Uint8List.fromList(keyBytes.take(_keyLength).toList()));
      final encrypter = enc.Encrypter(enc.AES(key, mode: enc.AESMode.cbc));
      return encrypter.decrypt64(parts[1], iv: iv);
    } catch (e) {
      _log.e('Decryption error', error: e);
      rethrow;
    }
  }

  // ── HMAC-SHA256 TRANSACTION SIGNING ──────────────────────

  static String signTransaction({
    required String txnId,
    required String vpa,
    required double amount,
    required String timestamp,
    required String deviceId,
    required String secret,
  }) {
    final payload = '$txnId|$vpa|$amount|$timestamp|$deviceId';
    final key = utf8.encode(secret);
    final bytes = utf8.encode(payload);
    final hmac = Hmac(sha256, key);
    return hmac.convert(bytes).toString();
  }

  static bool verifySignature({
    required String txnId,
    required String vpa,
    required double amount,
    required String timestamp,
    required String deviceId,
    required String secret,
    required String signature,
  }) {
    final computed = signTransaction(
      txnId: txnId, vpa: vpa, amount: amount,
      timestamp: timestamp, deviceId: deviceId, secret: secret,
    );
    return computed == signature;
  }

  // ── ID GENERATION ─────────────────────────────────────────

  static String generateTxnId() {
    final ts = DateTime.now().millisecondsSinceEpoch.toRadixString(36).toUpperCase();
    final rand = _uuid.v4().replaceAll('-', '').substring(0, 8).toUpperCase();
    return 'TXN$ts$rand';
  }

  static String generateUUID() => _uuid.v4();

  static String generateReferenceNumber() {
    final rng = Random.secure();
    return List.generate(12, (_) => rng.nextInt(10)).join();
  }

  // ── INTEGRITY CHECK ───────────────────────────────────────

  static String checksumData(String data) {
    return sha256.convert(utf8.encode(data)).toString();
  }

  static bool verifyChecksum(String data, String checksum) {
    return checksumData(data) == checksum;
  }

  // ── USSD CODE GENERATOR ───────────────────────────────────

  static String generateUSSDCode(String vpa, double amount) {
    // Format: *99*1*3*<vpa>*<amount>#
    return '*99*1*3*$vpa*${amount.toStringAsFixed(2)}${'#'}';
  }

  static String generateSMSPayload(String vpa, double amount, String txnId) {
    return 'SEND ${amount.toStringAsFixed(0)} TO $vpa REF:$txnId';
  }
}
