import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../providers/app_providers.dart';

class AnalyticsTab extends ConsumerStatefulWidget {
  const AnalyticsTab({super.key});
  @override
  ConsumerState<AnalyticsTab> createState() => _AnalyticsTabState();
}
class _AnalyticsTabState extends ConsumerState<AnalyticsTab> {
  String _range = 'week';

  @override
  Widget build(BuildContext context) {
    final txns = ref.watch(transactionsProvider);
    final user = ref.watch(userProvider);
    final now = DateTime.now();
    final days = {'week': 7, 'month': 30, 'year': 365}[_range] ?? 7;
    final filtered = txns.where((t) => t.isDebit && now.difference(t.timestamp).inDays < days).toList();
    final total = filtered.fold(0.0, (s, t) => s + t.amount);
    final byCategory = <String, double>{};
    for (final t in filtered) { byCategory[t.category ?? 'Others'] = (byCategory[t.category ?? 'Others'] ?? 0) + t.amount; }
    final fmt = NumberFormat.currency(locale: 'en_IN', symbol: '₹');

    return ListView(padding: const EdgeInsets.symmetric(horizontal: 20), children: [
      const SizedBox(height: 8),
      Text('Financial Insights', style: AppTextStyles.headlineLarge),
      const SizedBox(height: 16),
      // Range selector
      Row(children: ['week', 'month', 'year'].map((r) => Padding(
        padding: const EdgeInsets.only(right: 8),
        child: GestureDetector(
          onTap: () => setState(() => _range = r),
          child: Container(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8), decoration: BoxDecoration(color: _range == r ? AppColors.primary : AppColors.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: _range == r ? AppColors.primary : AppColors.border)),
            child: Text(r[0].toUpperCase() + r.substring(1), style: AppTextStyles.labelLarge.copyWith(color: _range == r ? Colors.white : AppColors.textTertiary))),
        ),
      )).toList()),
      const SizedBox(height: 20),
      // Total card
      Container(padding: const EdgeInsets.all(24), decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [AppColors.surface, AppColors.surfaceVariant]), borderRadius: BorderRadius.circular(24), border: Border.all(color: AppColors.border)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Total Spent', style: AppTextStyles.bodySmall.copyWith(letterSpacing: 1, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text(fmt.format(total), style: AppTextStyles.amountLarge.copyWith(color: AppColors.error)),
          Text('${filtered.length} transactions this $_range', style: AppTextStyles.bodySmall),
        ]),
      ),
      const SizedBox(height: 20),
      if (byCategory.isNotEmpty) ...[
        Text('By Category', style: AppTextStyles.titleMedium),
        const SizedBox(height: 14),
        ...byCategory.entries.map((e) {
          final pct = total > 0 ? e.value / total : 0.0;
          final catColors = {'Food & Dining': AppColors.catFood, 'Transport': AppColors.catTransport, 'Shopping': AppColors.catShopping, 'Bills & Recharge': AppColors.catBills, 'Others': AppColors.catOthers};
          final col = catColors[e.key] ?? AppColors.catOthers;
          return Padding(padding: const EdgeInsets.only(bottom: 16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text(e.key, style: AppTextStyles.titleMedium.copyWith(fontSize: 13)),
              Text(fmt.format(e.value), style: AppTextStyles.titleMedium.copyWith(color: col, fontSize: 13)),
            ]),
            const SizedBox(height: 6),
            ClipRRect(borderRadius: BorderRadius.circular(99), child: LinearProgressIndicator(value: pct, backgroundColor: AppColors.surface, valueColor: AlwaysStoppedAnimation(col), minHeight: 8)),
          ]));
        }),
      ],
      const SizedBox(height: 20),
      // Security summary
      Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.border)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [const Text('🛡️', style: TextStyle(fontSize: 18)), const SizedBox(width: 8), Text('Security Summary', style: AppTextStyles.titleMedium)]),
          const SizedBox(height: 14),
          ...[
            ('KYC Status', user?.kycLevel ?? 'FULL', AppColors.success),
            ('Daily Limit', '₹${NumberFormat('#,##,###').format(user?.dailyLimit ?? 100000)}', AppColors.primaryLight),
            ('Per Txn Limit', '₹${NumberFormat('#,##,###').format(user?.perTxnLimit ?? 100000)}', AppColors.primaryLight),
            ('Offline Limit', '₹${NumberFormat('#,##,###').format(user?.offlineLimit ?? 2000)}', AppColors.warning),
            ('Linked Banks', '${user?.banks.length ?? 0}', AppColors.primaryLight),
          ].map((r) => Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(r.$1, style: AppTextStyles.bodySmall), Text(r.$2.toString(), style: AppTextStyles.labelLarge.copyWith(color: r.$3 as Color))]))),
        ]),
      ),
      const SizedBox(height: 80),
    ]);
  }
}
