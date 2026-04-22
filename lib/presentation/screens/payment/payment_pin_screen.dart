import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../services/payment_service.dart';
import '../../../services/biometric_service.dart';
import '../../../services/notification_service.dart';
import '../../providers/app_providers.dart';

class PaymentPinScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic> extra;
  const PaymentPinScreen({super.key, required this.extra});
  @override
  ConsumerState<PaymentPinScreen> createState() => _PaymentPinScreenState();
}

class _PaymentPinScreenState extends ConsumerState<PaymentPinScreen> with SingleTickerProviderStateMixin {
  String _pin = '';
  String _error = '';
  bool _loading = false;
  late final AnimationController _shakeCtrl;
  late final Animation<double> _shakeAnim;

  @override
  void initState() {
    super.initState();
    _shakeCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _shakeAnim = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _shakeCtrl, curve: Curves.elasticIn));
    _tryBiometric();
  }

  @override
  void dispose() { _shakeCtrl.dispose(); super.dispose(); }

  Future<void> _tryBiometric() async {
    final enabled = await BiometricService.isAvailable();
    if (enabled && mounted) {
      final auth = await BiometricService.authenticate(reason: 'Authenticate to pay ₹${widget.extra['amount']}');
      if (auth && mounted) _processWith('BIOMETRIC');
    }
  }

  void _onDigit(String d) {
    if (_pin.length >= 6 || _loading) return;
    setState(() { _pin += d; _error = ''; });
    if (_pin.length == 4) {
      Future.delayed(const Duration(milliseconds: 120), () => _processWith(_pin));
    }
  }

  void _onDelete() => setState(() { if (_pin.isNotEmpty) _pin = _pin.substring(0, _pin.length - 1); });

  Future<void> _processWith(String pin) async {
    setState(() => _loading = true);
    final user = ref.read(userProvider);
    final isOnline = ref.read(isOnlineProvider);
    if (user == null) { setState(() { _loading = false; _error = 'User not found'; }); return; }

    final result = await PaymentService.initiatePayment(
      user: user, toVpa: widget.extra['vpa'] as String,
      toName: widget.extra['name'] as String,
      amount: (widget.extra['amount'] as num).toDouble(),
      pin: pin, isOnline: isOnline,
      note: widget.extra['note'] as String? ?? '',
      bankId: widget.extra['bankId'] as String?,
    );

    if (!mounted) return;
    result.fold(
      (failure) {
        HapticFeedback.heavyImpact();
        _shakeCtrl.forward(from: 0);
        setState(() { _loading = false; _error = failure.message; _pin = ''; });
      },
      (payResult) {
        HapticFeedback.lightImpact();
        ref.read(transactionsProvider.notifier).addTransaction(payResult.transaction);
        ref.read(userProvider.notifier).deductBalance((widget.extra['amount'] as num).toDouble(), widget.extra['bankId'] as String?);
        if (isOnline) NotificationService.showPaymentSuccess(name: widget.extra['name'] as String, amount: (widget.extra['amount'] as num).toDouble());
        else NotificationService.showPaymentQueued(payResult.transaction.txnId);
        context.go('/payment-success', extra: {
          'txn': payResult.transaction, 'ussdCode': payResult.ussdCode,
          'smsPayload': payResult.smsPayload, 'isOnline': isOnline,
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final vpa = widget.extra['vpa'] as String;
    final name = widget.extra['name'] as String;
    final amount = (widget.extra['amount'] as num).toDouble();
    final isOnline = ref.watch(isOnlineProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(child: Column(children: [
        Padding(padding: const EdgeInsets.fromLTRB(20, 16, 20, 0), child: Row(children: [
          IconButton(onPressed: () => context.go('/payment-detail', extra: {'vpa': vpa, 'name': name, 'amount': amount, 'note': widget.extra['note']}), icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textPrimary)),
          Text('Confirm Payment', style: AppTextStyles.headlineMedium),
        ])),
        Expanded(child: Padding(padding: const EdgeInsets.all(24), child: Column(children: [
          const SizedBox(height: 20),
          // Payment summary
          Container(padding: const EdgeInsets.all(24), decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [AppColors.surface, AppColors.surfaceVariant]), borderRadius: BorderRadius.circular(24), border: Border.all(color: AppColors.border)),
            child: Column(children: [
              Container(width: 64, height: 64, decoration: BoxDecoration(gradient: const LinearGradient(colors: [AppColors.primary, AppColors.secondary]), borderRadius: BorderRadius.circular(22)),
                child: Center(child: Text(name.isNotEmpty ? name[0].toUpperCase() : '?', style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w800, fontFamily: 'DMSans')))),
              const SizedBox(height: 12),
              Text(name, style: AppTextStyles.titleLarge),
              Text(vpa, style: AppTextStyles.monospace.copyWith(fontSize: 12, color: AppColors.textTertiary)),
              const SizedBox(height: 16),
              Text('₹${amount.toStringAsFixed(amount % 1 == 0 ? 0 : 2)}', style: AppTextStyles.amountLarge.copyWith(color: AppColors.primaryLight)),
              if (!isOnline) ...[
                const SizedBox(height: 10),
                Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), decoration: BoxDecoration(color: AppColors.warningLight, borderRadius: BorderRadius.circular(20)),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [const Text('📡', style: TextStyle(fontSize: 14)), const SizedBox(width: 6), Text('Offline · USSD', style: AppTextStyles.labelSmall.copyWith(color: AppColors.warning))])),
              ],
            ]),
          ),
          const SizedBox(height: 36),
          Text('Enter UPI PIN', style: AppTextStyles.titleLarge),
          const SizedBox(height: 4),
          Text('Demo PIN: 1234', style: AppTextStyles.bodySmall.copyWith(color: AppColors.textTertiary)),
          const SizedBox(height: 24),
          // PIN dots
          AnimatedBuilder(
            animation: _shakeAnim,
            builder: (_, __) => Transform.translate(
              offset: Offset(_error.isNotEmpty ? 12 * (_shakeCtrl.value < 0.5 ? _shakeCtrl.value * 2 - 1 : 1 - (_shakeCtrl.value - 0.5) * 2) : 0, 0),
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(4, (i) => AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.symmetric(horizontal: 10),
                width: 18, height: 18,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i < _pin.length ? AppColors.primary : Colors.transparent,
                  border: Border.all(color: i < _pin.length ? AppColors.primary : AppColors.border, width: 2),
                ),
              ))),
            ),
          ),
          if (_error.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(_error, style: AppTextStyles.labelLarge.copyWith(color: AppColors.error), textAlign: TextAlign.center),
          ],
          const Spacer(),
          // Numpad
          if (_loading) const CircularProgressIndicator(color: AppColors.primary)
          else _NumPad(onDigit: _onDigit, onDelete: _onDelete),
          const SizedBox(height: 20),
          Text('🔐 256-bit AES encrypted · NPCI compliant', style: AppTextStyles.labelSmall.copyWith(color: AppColors.textDisabled)),
        ]))),
      ])),
    );
  }
}

class _NumPad extends StatelessWidget {
  final void Function(String) onDigit;
  final VoidCallback onDelete;
  const _NumPad({required this.onDigit, required this.onDelete});

  static const _keys = ['1','2','3','4','5','6','7','8','9','','0','⌫'];

  @override
  Widget build(BuildContext context) {
    return GridView.count(crossAxisCount: 3, shrinkWrap: true, childAspectRatio: 1.8, mainAxisSpacing: 12, crossAxisSpacing: 12, physics: const NeverScrollableScrollPhysics(), children: _keys.map((k) {
      if (k.isEmpty) return const SizedBox.shrink();
      if (k == '⌫') return _KeyButton(label: k, onTap: () => onDelete(), isDelete: true);
      return _KeyButton(label: k, onTap: () => onDigit(k));
    }).toList());
  }
}

class _KeyButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool isDelete;
  const _KeyButton({required this.label, required this.onTap, this.isDelete = false});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () { HapticFeedback.selectionClick(); onTap(); },
      child: Container(
        decoration: BoxDecoration(color: isDelete ? AppColors.errorLight : AppColors.surface, borderRadius: BorderRadius.circular(18), border: Border.all(color: isDelete ? AppColors.error.withOpacity(0.3) : AppColors.border)),
        child: Center(child: Text(label, style: isDelete ? AppTextStyles.titleLarge.copyWith(color: AppColors.error, fontSize: 20) : AppTextStyles.amountMedium.copyWith(fontSize: 24))),
      ),
    );
  }
}
