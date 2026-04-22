import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../services/qr_service.dart';
import '../../providers/app_providers.dart';

class PaymentDetailScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic> extra;
  const PaymentDetailScreen({super.key, required this.extra});
  @override
  ConsumerState<PaymentDetailScreen> createState() => _PaymentDetailScreenState();
}

class _PaymentDetailScreenState extends ConsumerState<PaymentDetailScreen> {
  final _amtCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  static const _quickAmounts = [50, 100, 200, 500, 1000, 2000];

  late String _vpa;
  late String _name;
  late double _amount;
  late String _note;

  @override
  void initState() {
    super.initState();
    _vpa = widget.extra['vpa'] as String;
    _name = widget.extra['name'] as String;
    _amount = (widget.extra['amount'] as num).toDouble();
    _note = widget.extra['note'] as String? ?? '';
    if (_amount > 0) _amtCtrl.text = _amount.toStringAsFixed(_amount % 1 == 0 ? 0 : 2);
    _noteCtrl.text = _note;
    _amtCtrl.addListener(() => setState(() => _amount = double.tryParse(_amtCtrl.text) ?? 0));
  }

  @override
  void dispose() { _amtCtrl.dispose(); _noteCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final isOnline = ref.watch(isOnlineProvider);
    final user = ref.watch(userProvider);
    final selectedBankId = ref.watch(selectedBankProvider);
    final bank = user?.banks.firstWhere((b) => b.id == (selectedBankId ?? user.primaryBank?.id), orElse: () => user!.banks.first);
    final offlineLimit = user?.offlineLimit ?? 2000;
    final perTxnLimit = user?.perTxnLimit ?? 100000;
    final maxLimit = isOnline ? perTxnLimit : offlineLimit;

    final isValid = _amount > 0 && _amount <= maxLimit && (_amount <= (bank?.balance ?? 0)) && QRService.isValidVPA(_vpa);
    final fmt = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 2);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(child: Column(children: [
        // Header
        Padding(padding: const EdgeInsets.fromLTRB(20, 16, 20, 0), child: Row(children: [
          IconButton(onPressed: () => context.go('/home'), icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textPrimary)),
          Text('Send Money', style: AppTextStyles.headlineMedium),
          const Spacer(),
          Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: isOnline ? AppColors.successLight : AppColors.warningLight, borderRadius: BorderRadius.circular(20)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Container(width: 6, height: 6, decoration: BoxDecoration(shape: BoxShape.circle, color: isOnline ? AppColors.success : AppColors.warning)),
              const SizedBox(width: 5),
              Text(isOnline ? 'ONLINE' : 'OFFLINE', style: AppTextStyles.labelSmall.copyWith(color: isOnline ? AppColors.success : AppColors.warning)),
            ]),
          ),
        ])),
        const SizedBox(height: 4),
        Expanded(child: ListView(padding: const EdgeInsets.symmetric(horizontal: 20), children: [
          const SizedBox(height: 12),
          // Recipient card
          Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.border)),
            child: Row(children: [
              Container(width: 52, height: 52, decoration: BoxDecoration(gradient: const LinearGradient(colors: [AppColors.primary, AppColors.secondary]), borderRadius: BorderRadius.circular(18)),
                child: Center(child: Text(_name.isNotEmpty ? _name[0].toUpperCase() : '?', style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800, fontFamily: 'DMSans')))),
              const SizedBox(width: 14),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(_name, style: AppTextStyles.titleLarge),
                Text(_vpa, style: AppTextStyles.monospace.copyWith(fontSize: 12, color: AppColors.textTertiary)),
              ])),
              Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: AppColors.successLight, borderRadius: BorderRadius.circular(20)),
                child: Text('✓ VERIFIED', style: AppTextStyles.labelSmall.copyWith(color: AppColors.success))),
            ]),
          ),
          const SizedBox(height: 16),
          // Amount input
          Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(20), border: Border.all(color: _amount > maxLimit ? AppColors.error : AppColors.border)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('AMOUNT', style: AppTextStyles.labelSmall.copyWith(letterSpacing: 1.5)),
              const SizedBox(height: 10),
              Row(children: [
                Text('₹', style: AppTextStyles.amountLarge.copyWith(color: AppColors.textTertiary, fontSize: 32, fontWeight: FontWeight.w300)),
                const SizedBox(width: 8),
                Expanded(child: TextField(controller: _amtCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true), style: AppTextStyles.amountLarge.copyWith(fontSize: 36), decoration: const InputDecoration(border: InputBorder.none, filled: false, contentPadding: EdgeInsets.zero, hintText: '0', hintStyle: TextStyle(color: AppColors.textDisabled, fontSize: 36, fontWeight: FontWeight.w800)))),
              ]),
              const SizedBox(height: 14),
              Wrap(spacing: 8, runSpacing: 8, children: _quickAmounts.map((amt) => GestureDetector(
                onTap: () => _amtCtrl.text = amt.toString(),
                child: Container(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7), decoration: BoxDecoration(color: _amount == amt ? AppColors.primary : AppColors.background, borderRadius: BorderRadius.circular(20), border: Border.all(color: _amount == amt ? AppColors.primary : AppColors.border)),
                  child: Text('₹$amt', style: AppTextStyles.labelLarge.copyWith(color: _amount == amt ? Colors.white : AppColors.textTertiary))),
              )).toList()),
            ]),
          ),
          const SizedBox(height: 12),
          // Note
          Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.border)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('NOTE (OPTIONAL)', style: AppTextStyles.labelSmall.copyWith(letterSpacing: 1.5)),
              const SizedBox(height: 8),
              TextField(controller: _noteCtrl, onChanged: (v) => setState(() => _note = v), decoration: const InputDecoration(border: InputBorder.none, filled: false, contentPadding: EdgeInsets.zero, hintText: "What's this for?"), style: AppTextStyles.bodyLarge),
            ]),
          ),
          const SizedBox(height: 12),
          // Bank selector
          if (bank != null) Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.border)),
            child: Row(children: [
              Container(width: 40, height: 40, decoration: BoxDecoration(color: Color(bank.colorValue), borderRadius: BorderRadius.circular(12)), child: const Center(child: Text('🏦', style: TextStyle(fontSize: 18)))),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(bank.name, style: AppTextStyles.titleMedium), Text('${bank.maskedAccountNo} · ${fmt.format(bank.balance)}', style: AppTextStyles.bodySmall)])),
              const Icon(Icons.chevron_right_rounded, color: AppColors.textTertiary),
            ]),
          ),
          const SizedBox(height: 12),
          // Warnings
          if (!isOnline) Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: AppColors.warningLight, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.warning.withOpacity(0.3))),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('📡 Offline Payment', style: AppTextStyles.labelLarge.copyWith(color: AppColors.warning)),
              const SizedBox(height: 6),
              Text('Will be processed via USSD (*99#). Max limit: ${fmt.format(offlineLimit)}. Auto-syncs when internet restores.', style: AppTextStyles.bodySmall.copyWith(height: 1.6)),
            ]),
          ),
          if (_amount > maxLimit) Container(margin: const EdgeInsets.only(top: 8), padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: AppColors.errorLight, borderRadius: BorderRadius.circular(14)),
            child: Text('⚠️ Exceeds ${isOnline ? "" : "offline "}limit of ${fmt.format(maxLimit)}', style: AppTextStyles.labelLarge.copyWith(color: AppColors.error))),
          if (_amount > (bank?.balance ?? 0) && _amount > 0) Container(margin: const EdgeInsets.only(top: 8), padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: AppColors.errorLight, borderRadius: BorderRadius.circular(14)),
            child: Text('⚠️ Insufficient balance', style: AppTextStyles.labelLarge.copyWith(color: AppColors.error))),
        ])),
        // Pay button
        Container(padding: const EdgeInsets.fromLTRB(20, 12, 20, 28), decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.border))),
          child: ElevatedButton(
            onPressed: isValid ? () => context.go('/payment-pin', extra: {'vpa': _vpa, 'name': _name, 'amount': _amount, 'note': _noteCtrl.text, 'bankId': selectedBankId ?? user?.primaryBank?.id}) : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: isValid ? AppColors.primary : AppColors.surface,
              foregroundColor: isValid ? Colors.white : AppColors.textDisabled,
              elevation: isValid ? 0 : 0,
              shadowColor: Colors.transparent,
            ),
            child: Text(isOnline ? '⚡ Pay Now' : '📡 Queue Offline Payment', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
          ),
        ),
      ])),
    );
  }
}
