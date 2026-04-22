import 'package:flutter_test/flutter_test.dart';
import 'package:payzap/core/crypto/crypto_service.dart';

void main() {
  group('CryptoService', () {
    test('hashPin: same pin+salt produces same hash', () {
      const pin = '1234';
      const salt = 'test_salt_abc123';
      final h1 = CryptoService.hashPin(pin, salt);
      final h2 = CryptoService.hashPin(pin, salt);
      expect(h1, equals(h2));
    });

    test('hashPin: different salt produces different hash', () {
      const pin = '1234';
      final h1 = CryptoService.hashPin(pin, 'salt1');
      final h2 = CryptoService.hashPin(pin, 'salt2');
      expect(h1, isNot(equals(h2)));
    });

    test('verifyPin: correct pin returns true', () {
      const pin = '1234';
      final salt = CryptoService.generateSalt();
      final hash = CryptoService.hashPin(pin, salt);
      expect(CryptoService.verifyPin(pin, salt, hash), isTrue);
    });

    test('verifyPin: wrong pin returns false', () {
      const pin = '1234';
      const wrongPin = '0000';
      final salt = CryptoService.generateSalt();
      final hash = CryptoService.hashPin(pin, salt);
      expect(CryptoService.verifyPin(wrongPin, salt, hash), isFalse);
    });

    test('generateSalt: produces unique salts', () {
      final s1 = CryptoService.generateSalt();
      final s2 = CryptoService.generateSalt();
      expect(s1, isNot(equals(s2)));
    });

    test('encrypt/decrypt roundtrip', () {
      final key = CryptoService.generateEncryptionKey();
      const plaintext = '{"txnId":"TXN123","amount":500.0}';
      final encrypted = CryptoService.encrypt(plaintext, key);
      final decrypted = CryptoService.decrypt(encrypted, key);
      expect(decrypted, equals(plaintext));
    });

    test('encrypt: different calls produce different ciphertexts (IV randomness)', () {
      final key = CryptoService.generateEncryptionKey();
      const plaintext = 'test data';
      final c1 = CryptoService.encrypt(plaintext, key);
      final c2 = CryptoService.encrypt(plaintext, key);
      expect(c1, isNot(equals(c2)));
    });

    test('signTransaction: deterministic for same inputs', () {
      final sig1 = CryptoService.signTransaction(txnId: 'T1', vpa: 'test@upi', amount: 100, timestamp: '2025-01-01', deviceId: 'DEV1', secret: 'SECRET');
      final sig2 = CryptoService.signTransaction(txnId: 'T1', vpa: 'test@upi', amount: 100, timestamp: '2025-01-01', deviceId: 'DEV1', secret: 'SECRET');
      expect(sig1, equals(sig2));
    });

    test('generateTxnId: always starts with TXN', () {
      for (var i = 0; i < 20; i++) {
        expect(CryptoService.generateTxnId(), startsWith('TXN'));
      }
    });

    test('generateUSSDCode: correct format', () {
      final code = CryptoService.generateUSSDCode('test@upi', 500.0);
      expect(code, equals('*99*1*3*test@upi*500.00#'));
    });

    test('checksumData: consistent', () {
      const data = 'transaction_data_123';
      final c1 = CryptoService.checksumData(data);
      final c2 = CryptoService.checksumData(data);
      expect(c1, equals(c2));
    });
  });
}
