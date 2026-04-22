import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../providers/app_providers.dart';
import '../../../widgets/transaction_tile.dart';

class HistoryTab extends ConsumerWidget {
  const HistoryTab({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final txns = ref.watch(transactionsProvider);
    final pending = txns.where((t) => t.isPendingSync).toList();
    return ListView(padding: const EdgeInsets.symmetric(horizontal: 20), children: [
      const SizedBox(height: 8),
      Text('Transaction History', style: AppTextStyles.headlineLarge),
      const SizedBox(height: 16),
      if (pending.isNotEmpty) ...[
        Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: AppColors.warningLight, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.warning.withOpacity(0.3))),
          child: Row(children: [
            const Text('📡', style: TextStyle(fontSize: 18)),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${pending.length} Offline Transaction(s) Pending', style: AppTextStyles.labelLarge.copyWith(color: AppColors.warning)),
              Text('Will sync when internet restores', style: AppTextStyles.bodySmall),
            ])),
          ]),
        ),
        const SizedBox(height: 16),
      ],
      ...txns.map((t) => TransactionTile(txn: t, onTap: () => context.go('/transaction/${t.id}'))),
      const SizedBox(height: 80),
    ]);
  }
}
