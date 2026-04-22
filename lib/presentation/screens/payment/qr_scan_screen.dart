import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../services/qr_service.dart';

class QRScanScreen extends ConsumerStatefulWidget {
  const QRScanScreen({super.key});
  @override
  ConsumerState<QRScanScreen> createState() => _QRScanScreenState();
}

class _QRScanScreenState extends ConsumerState<QRScanScreen> {
  final _ctrl = MobileScannerController(detectionSpeed: DetectionSpeed.noDuplicates);
  bool _scanned = false;
  bool _torchOn = false;

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  void _onDetect(BarcodeCapture capture) {
    if (_scanned) return;
    final raw = capture.barcodes.firstOrNull?.rawValue;
    if (raw == null) return;
    final result = QRService.parse(raw);
    if (!result.isValid) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: const Text('Invalid QR code. Try again.'), backgroundColor: AppColors.error, behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))));
      return;
    }
    setState(() => _scanned = true);
    _ctrl.stop();
    context.go('/payment-detail', extra: {'vpa': result.vpa, 'name': result.name, 'amount': result.amount, 'note': result.note});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(children: [
        MobileScanner(controller: _ctrl, onDetect: _onDetect),
        // Overlay
        CustomPaint(size: MediaQuery.of(context).size, painter: _ScanOverlayPainter()),
        // Top bar
        SafeArea(child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(children: [
            IconButton(onPressed: () => context.go('/home'), icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white)),
            const Spacer(),
            Text('Scan QR', style: AppTextStyles.headlineMedium.copyWith(color: Colors.white)),
            const Spacer(),
            IconButton(onPressed: () { _ctrl.toggleTorch(); setState(() => _torchOn = !_torchOn); }, icon: Icon(_torchOn ? Icons.flash_on_rounded : Icons.flash_off_rounded, color: Colors.white)),
          ]),
        )),
        // Bottom hint
        Positioned(bottom: 60, left: 20, right: 20, child: Column(children: [
          Container(padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12), decoration: BoxDecoration(color: Colors.black.withOpacity(0.7), borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.white.withOpacity(0.2))),
            child: Text('Point camera at UPI QR code', style: AppTextStyles.bodyMedium.copyWith(color: Colors.white), textAlign: TextAlign.center)),
          const SizedBox(height: 16),
          // Demo scan button (for simulator/emulator)
          TextButton(
            onPressed: () {
              final demoQRs = ['upi://pay?pa=swiggy@icici&pn=Swiggy%20Food&am=349&cu=INR&tn=Food%20Order&mc=5411', 'upi://pay?pa=rahuldev@paytm&pn=Rahul%20Dev&cu=INR', 'upi://pay?pa=metro@sbi&pn=Metro%20Rail&am=89&cu=INR&mc=4111'];
              final raw = demoQRs[DateTime.now().millisecond % 3];
              final result = QRService.parse(raw);
              context.go('/payment-detail', extra: {'vpa': result.vpa, 'name': result.name, 'amount': result.amount, 'note': result.note});
            },
            child: Text('Demo Scan (Simulator)', style: AppTextStyles.bodySmall.copyWith(color: AppColors.primaryLight)),
          ),
        ])),
      ]),
    );
  }
}

class _ScanOverlayPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.black.withOpacity(0.5);
    final w = size.width, h = size.height;
    const sq = 260.0;
    final l = (w - sq) / 2, t = (h - sq) / 2;
    final rect = Rect.fromLTWH(l, t, sq, sq);
    canvas.drawPath(Path()
      ..addRect(Rect.fromLTWH(0, 0, w, h))
      ..addRRect(RRect.fromRectAndRadius(rect, const Radius.circular(16)))
      ..fillType = PathFillType.evenOdd, paint);
    // Corner brackets
    final cornerPaint = Paint()..color = AppColors.primary..strokeWidth = 4..style = PaintingStyle.stroke..strokeCap = StrokeCap.round;
    const len = 30.0, r = 16.0;
    for (final corner in [Offset(l, t), Offset(l + sq, t), Offset(l, t + sq), Offset(l + sq, t + sq)]) {
      final dx = corner.dx == l ? 1 : -1;
      final dy = corner.dy == t ? 1 : -1;
      canvas.drawLine(Offset(corner.dx + dx * r, corner.dy), Offset(corner.dx + dx * (r + len), corner.dy), cornerPaint);
      canvas.drawLine(Offset(corner.dx, corner.dy + dy * r), Offset(corner.dx, corner.dy + dy * (r + len)), cornerPaint);
    }
  }
  @override
  bool shouldRepaint(_) => false;
}
