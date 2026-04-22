import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../data/models/user_model.dart';

class BalanceCard extends StatefulWidget {
  final UserModel user;
  const BalanceCard({super.key, required this.user});
  @override
  State<BalanceCard> createState() => _BalanceCardState();
}
class _BalanceCardState extends State<BalanceCard> {
  bool _hidden = false;
  @override
  Widget build(BuildContext context) {
    final bank = widget.user.primaryBank;
    final fmt = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 2);
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: AppColors.cardGradient), borderRadius: BorderRadius.circular(24), boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.3), blurRadius: 30, offset: const Offset(0, 10))]),
      child: Stack(children: [
        // Decorative circles
        Positioned(top: -30, right: -30, child: Container(width: 120, height: 120, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withOpacity(0.05)))),
        Positioned(bottom: -20, left: -20, child: Container(width: 80, height: 80, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withOpacity(0.04)))),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Available Balance', style: AppTextStyles.bodySmall.copyWith(color: Colors.white.withOpacity(0.7))),
              const SizedBox(height: 4),
              AnimatedSwitcher(duration: const Duration(milliseconds: 300), child: _hidden
                ? Text('₹ ••••••', key: const ValueKey('hidden'), style: AppTextStyles.amountLarge.copyWith(color: Colors.white, letterSpacing: 2))
                : Text(bank != null ? fmt.format(bank.balance) : '—', key: const ValueKey('shown'), style: AppTextStyles.amountLarge.copyWith(color: Colors.white))),
            ]),
            const Spacer(),
            GestureDetector(
              onTap: () => setState(() => _hidden = !_hidden),
              child: Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7), decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.white.withOpacity(0.2))),
                child: Text('UPI', style: AppTextStyles.labelLarge.copyWith(color: Colors.white.withOpacity(0.9), fontSize: 11, letterSpacing: 1.5))),
            ),
          ]),
          const SizedBox(height: 8),
          if (bank != null) Text('${bank.name} · ${bank.maskedAccountNo}', style: AppTextStyles.bodySmall.copyWith(color: Colors.white.withOpacity(0.6))),
          const SizedBox(height: 4),
          Text(widget.user.vpa, style: AppTextStyles.monospace.copyWith(color: Colors.white.withOpacity(0.5), fontSize: 11)),
        ]),
      ]),
    );
  }
}
