import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../data/models/transaction_model.dart';

class PaymentSuccessScreen extends StatefulWidget {
  final Map<String, dynamic> extra;
  const PaymentSuccessScreen({super.key, required this.extra});
  @override
  State<PaymentSuccessScreen> createState() => _PaymentSuccessScreenState();
}

class _PaymentSuccessScreenState extends State<PaymentSuccessScreen> with TickerProviderStateMixin {
  late final AnimationController _iconCtrl;
  late final AnimationController _slideCtrl;
  late final Animation<double> _iconScale;
  late final Animation<double> _slideAnim;

  @override
  void initState() {
    super.initState();
    _iconCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
    _slideCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _iconScale = CurvedAnimation(parent: _iconCtrl, curve: Curves.elasticOut).drive(Tween(begin: 0.0, end: 1.0));
    _slideAnim = CurvedAnimation(parent: _slideCtrl, curve: Curves.easeOut).drive(Tween(begin: 40.0, end: 0.0));
    HapticFeedback.lightImpact();
    _iconCtrl.forward();
    Future.delayed(const Duration(milliseconds: 300), () => _slideCtrl.forward());
  }

  @override
  void dispose() { _iconCtrl.dispose(); _slideCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final txn = widget.extra['txn'] as TransactionModel;
    final ussdCode = widget.extra['ussdCode'] as String? ?? '';
    final isOnline = widget.extra['isOnline'] as bool? ?? true;
    final fmt = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 2);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(children: [
          const Spacer(),
          // Success icon
          ScaleTransition(
            scale: _iconScale,
            child: Container(width: 110, height: 110, decoration: BoxDecoration(gradient: LinearGradient(colors: isOnline ? [AppColors.success, const Color(0xFF059669)] : [AppColors.warning, const Color(0xFFD97706)]), borderRadius: BorderRadius.circular(36), boxShadow: [BoxShadow(color: (isOnline ? AppColors.success : AppColors.warning).withOpacity(0.4), blurRadius: 40, spreadRadius: 0, offset: const Offset(0, 12))]),
              child: Center(child: Text(isOnline ? '✅' : '📡', style: const TextStyle(fontSize: 50)))),
          ),
          const SizedBox(height: 28),
          AnimatedBuilder(animation: _slideCtrl, builder: (_, __) => Transform.translate(
            offset: Offset(0, _slideAnim.value),
            child: Opacity(opacity: _slideCtrl.value, child: Column(children: [
              Text(isOnline ? 'Payment Sent!' : 'Queued Offline!', style: AppTextStyles.displayMedium, textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Text(isOnline ? '${fmt.format(txn.amount)} sent to ${txn.toName} successfully' : 'Queued via USSD. Will sync when internet restores.', style: AppTextStyles.bodyMedium, textAlign: TextAlign.center),
            ])),
          )),
          const SizedBox(height: 36),
          // Transaction details
          Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(24), border: Border.all(color: AppColors.border)),
            child: Column(children: [
              ...[
                ('Amount', fmt.format(txn.amount), AppColors.textPrimary),
                ('To', txn.toName, AppColors.textPrimary),
                ('UPI ID', txn.toVpa, AppColors.textSecondary),
                ('Transaction ID', txn.txnId, AppColors.primaryLight),
                ('Status', isOnline ? 'SUCCESS' : 'PENDING SYNC', isOnline ? AppColors.success : AppColors.warning),
                ('Method', txn.method, AppColors.textSecondary),
                ('Date', '${txn.timestamp.day}/${txn.timestamp.month}/${txn.timestamp.year} ${txn.timestamp.hour}:${txn.timestamp.minute.toString().padLeft(2, '0')}', AppColors.textSecondary),
              ].map((r) => Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text(r.$1, style: AppTextStyles.bodySmall),
                Flexible(child: Text(r.$2.toString(), style: AppTextStyles.labelLarge.copyWith(color: r.$3 as Color, fontFamily: r.$1 == 'Transaction ID' || r.$1 == 'UPI ID' ? 'SpaceMono' : 'DMSans', fontSize: 11), textAlign: TextAlign.right, overflow: TextOverflow.ellipsis)),
              ]))),
              if (!isOnline && ussdCode.isNotEmpty) ...[
                const Divider(color: AppColors.border),
                const SizedBox(height: 8),
                Align(alignment: Alignment.centerLeft, child: Text('USSD CODE', style: AppTextStyles.labelSmall.copyWith(letterSpacing: 1.5))),
                const SizedBox(height: 8),
                Container(width: double.infinity, padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
                  child: GestureDetector(
                    onTap: () { Clipboard.setData(ClipboardData(text: ussdCode)); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: const Text('USSD code copied!'), backgroundColor: AppColors.success, behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)))); },
                    child: Text(ussdCode, style: AppTextStyles.monospaceBold.copyWith(color: AppColors.success, fontSize: 13), textAlign: TextAlign.center),
                  )),
                const SizedBox(height: 8),
                Text('Tap to copy · Dial on your phone to complete', style: AppTextStyles.bodySmall, textAlign: TextAlign.center),
              ],
            ]),
          ),
          const Spacer(),
          Row(children: [
            Expanded(child: OutlinedButton.icon(icon: const Icon(Icons.share_outlined), label: const Text('Share Receipt'), onPressed: () {})),
            const SizedBox(width: 12),
            Expanded(child: ElevatedButton(onPressed: () => context.go('/home'), child: const Text('Back to Home'))),
          ]),
        ]),
      )),
    );
  }
}
