import 'package:flutter_test/flutter_test.dart';
import 'package:payzap/services/qr_service.dart';

void main() {
  group('QRService', () {
    test('parse: valid UPI QR with all params', () {
      const raw = 'upi://pay?pa=swiggy@icici&pn=Swiggy%20Food&am=349.00&cu=INR&tn=Food%20Order&mc=5411';
      final r = QRService.parse(raw);
      expect(r.isValid, isTrue);
      expect(r.vpa, equals('swiggy@icici'));
      expect(r.name, equals('Swiggy Food'));
      expect(r.amount, equals(349.0));
      expect(r.note, equals('Food Order'));
      expect(r.merchantCode, equals('5411'));
      expect(r.isMerchant, isTrue);
    });

    test('parse: UPI QR without amount', () {
      const raw = 'upi://pay?pa=rahul@paytm&pn=Rahul&cu=INR';
      final r = QRService.parse(raw);
      expect(r.isValid, isTrue);
      expect(r.amount, equals(0.0));
    });

    test('parse: raw VPA string', () {
      const raw = 'john.doe@oksbi';
      final r = QRService.parse(raw);
      expect(r.isValid, isTrue);
      expect(r.vpa, equals('john.doe@oksbi'));
    });

    test('parse: invalid string returns invalid', () {
      expect(QRService.parse('').isValid, isFalse);
      expect(QRService.parse('not-a-qr').isValid, isFalse);
      expect(QRService.parse('upi://pay?pa=&cu=INR').isValid, isFalse);
    });

    test('generate: creates valid UPI string', () {
      final qr = QRService.generate(vpa: 'test@upi', name: 'Test User', amount: 100.0, note: 'Hello');
      expect(qr, startsWith('upi://pay?'));
      expect(qr, contains('pa=test@upi'));
      expect(qr, contains('am=100.00'));
    });

    test('isValidVPA: valid formats', () {
      expect(QRService.isValidVPA('name@bank'), isTrue);
      expect(QRService.isValidVPA('john.doe@oksbi'), isTrue);
      expect(QRService.isValidVPA('user123@ybl'), isTrue);
    });

    test('isValidVPA: invalid formats', () {
      expect(QRService.isValidVPA('noatsign'), isFalse);
      expect(QRService.isValidVPA('@bank'), isFalse);
      expect(QRService.isValidVPA('name@'), isFalse);
    });
  });
}
