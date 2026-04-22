import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../providers/app_providers.dart';

class ProfileTab extends ConsumerWidget {
  const ProfileTab({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userProvider);
    if (user == null) return const SizedBox.shrink();
    final fmt = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 2);
    return ListView(padding: const EdgeInsets.symmetric(horizontal: 20), children: [
      const SizedBox(height: 8),
      Text('Profile', style: AppTextStyles.headlineLarge),
      const SizedBox(height: 16),
      // Avatar card
      Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [AppColors.surface, AppColors.surfaceVariant]), borderRadius: BorderRadius.circular(24), border: Border.all(color: AppColors.border)),
        child: Row(children: [
          Container(width: 68, height: 68, decoration: BoxDecoration(gradient: const LinearGradient(colors: [AppColors.primary, AppColors.secondary]), borderRadius: BorderRadius.circular(22)),
            child: Center(child: Text(user.name.split(' ').map((w) => w[0]).take(2).join(), style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800, fontFamily: 'DMSans')))),
          const SizedBox(width: 16),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(user.name, style: AppTextStyles.headlineMedium),
            Text(user.vpa, style: AppTextStyles.monospace.copyWith(fontSize: 12)),
            const SizedBox(height: 6),
            Row(children: [Container(width: 6, height: 6, decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.success)), const SizedBox(width: 6), Text('KYC Verified', style: AppTextStyles.labelSmall.copyWith(color: AppColors.success))]),
          ])),
        ]),
      ),
      const SizedBox(height: 20),
      Text('Linked Banks', style: AppTextStyles.titleMedium),
      const SizedBox(height: 12),
      ...user.banks.map((bank) => Container(margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(18), border: Border.all(color: bank.isPrimary ? AppColors.primary : AppColors.border, width: bank.isPrimary ? 1.5 : 1)),
        child: Row(children: [
          Container(width: 40, height: 40, decoration: BoxDecoration(color: Color(bank.colorValue), borderRadius: BorderRadius.circular(12)), child: const Center(child: Text('🏦', style: TextStyle(fontSize: 18)))),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(bank.name, style: AppTextStyles.titleMedium), Text(bank.maskedAccountNo, style: AppTextStyles.bodySmall)])),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [Text(fmt.format(bank.balance), style: AppTextStyles.titleMedium.copyWith(color: AppColors.success)), if (bank.isPrimary) Text('PRIMARY', style: AppTextStyles.labelSmall.copyWith(color: AppColors.primary))]),
        ]),
      )),
      const SizedBox(height: 20),
      Text('Settings', style: AppTextStyles.titleMedium),
      const SizedBox(height: 8),
      ...[
        ('🔐', 'Change UPI PIN', () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: const Text('Enter current PIN to proceed'), backgroundColor: AppColors.primary, behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))))),
        ('🤳', 'Biometric Authentication', () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: const Text('Biometric enabled!'), backgroundColor: AppColors.success, behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))))),
        ('📡', 'Offline Limits', () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Offline limit: ₹${user.offlineLimit.toStringAsFixed(0)} (RBI compliant)'), backgroundColor: AppColors.primary, behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))))),
        ('🔔', 'Notifications', () {}),
        ('📋', 'Transaction Limits', () {}),
        ('❓', 'Help & Support', () {}),
        ('⚖️', 'Privacy Policy', () {}),
      ].map((item) => ListTile(contentPadding: const EdgeInsets.symmetric(vertical: 2), leading: Text(item.$1, style: const TextStyle(fontSize: 22)), title: Text(item.$2, style: AppTextStyles.titleMedium.copyWith(fontSize: 14)), trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textDisabled), onTap: item.$3 as VoidCallback)),
      const SizedBox(height: 20),
      OutlinedButton.icon(
        onPressed: () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: const Text('Logged out securely'), backgroundColor: AppColors.error, behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)))),
        icon: const Icon(Icons.logout_rounded, color: AppColors.error),
        label: const Text('Log Out', style: TextStyle(color: AppColors.error)),
        style: OutlinedButton.styleFrom(side: const BorderSide(color: AppColors.error), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
      ),
      const SizedBox(height: 80),
    ]);
  }
}
