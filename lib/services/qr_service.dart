import 'package:logger/logger.dart';

class QRParseResult {
  final String vpa;
  final String name;
  final double amount;
  final String note;
  final String merchantCode;
  final String currency;
  final String referenceId;
  final bool isMerchant;
  final bool isValid;

  const QRParseResult({
    required this.vpa, required this.name,
    this.amount = 0.0, this.note = '',
    this.merchantCode = '', this.currency = 'INR',
    this.referenceId = '', this.isMerchant = false,
    required this.isValid,
  });

  static const invalid = QRParseResult(vpa: '', name: '', isValid: false);
}

class QRService {
  static final _log = Logger();

  /// Parse UPI QR string into structured result
  /// Supports: upi://pay?... and raw VPA strings
  static QRParseResult parse(String raw) {
    if (raw.isEmpty) return QRParseResult.invalid;
    try {
      if (raw.startsWith('upi://pay') || raw.startsWith('upi://')) {
        final uri = Uri.parse(raw.replaceFirst('upi://', 'https://dummy/'));
        final p = uri.queryParameters;
        final vpa = p['pa'] ?? '';
        if (vpa.isEmpty || !vpa.contains('@')) return QRParseResult.invalid;
        return QRParseResult(
          vpa: vpa,
          name: Uri.decodeComponent(p['pn'] ?? vpa.split('@').first),
          amount: double.tryParse(p['am'] ?? '0') ?? 0.0,
          note: Uri.decodeComponent(p['tn'] ?? ''),
          merchantCode: p['mc'] ?? '',
          currency: p['cu'] ?? 'INR',
          referenceId: p['tr'] ?? '',
          isMerchant: (p['mc']?.isNotEmpty ?? false),
          isValid: true,
        );
      }
      // Raw VPA
      if (raw.contains('@')) {
        return QRParseResult(
          vpa: raw.trim(),
          name: raw.split('@').first,
          isValid: true,
        );
      }
      return QRParseResult.invalid;
    } catch (e) {
      _log.e('QR parse error', error: e);
      return QRParseResult.invalid;
    }
  }

  /// Generate UPI QR string
  static String generate({
    required String vpa,
    required String name,
    double? amount,
    String? note,
    String? merchantCode,
  }) {
    final params = <String, String>{
      'pa': vpa,
      'pn': Uri.encodeComponent(name),
      'cu': 'INR',
    };
    if (amount != null && amount > 0) params['am'] = amount.toStringAsFixed(2);
    if (note != null && note.isNotEmpty) params['tn'] = Uri.encodeComponent(note);
    if (merchantCode != null && merchantCode.isNotEmpty) params['mc'] = merchantCode;
    final query = params.entries.map((e) => '${e.key}=${e.value}').join('&');
    return 'upi://pay?$query';
  }

  /// Validate VPA format
  static bool isValidVPA(String vpa) {
    return RegExp(r'^[a-zA-Z0-9._\-]+@[a-zA-Z]{2,}$').hasMatch(vpa.trim());
  }
}
