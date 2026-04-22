import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../data/models/transaction_model.dart';

class TransactionTile extends StatelessWidget {
  final TransactionModel txn;
  final VoidCallback onTap;
  const TransactionTile({super.key, required this.txn, required this.onTap});

  String _formatTime(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return DateFormat('d MMM').format(dt);
  }

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 2);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.border))),
        child: Row(children: [
          Container(width: 46, height: 46, decoration: BoxDecoration(color: txn.isDebit ? AppColors.errorLight : AppColors.successLight, borderRadius: BorderRadius.circular(16)),
            child: Center(child: Text(txn.isDebit ? '⬆️' : '⬇️', style: const TextStyle(fontSize: 18)))),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(txn.counterpartyName, style: AppTextStyles.titleMedium, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 3),
            Row(children: [
              Text(_formatTime(txn.timestamp), style: AppTextStyles.bodySmall),
              if (txn.isPendingSync) ...[
                const SizedBox(width: 6),
                Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1), decoration: BoxDecoration(color: AppColors.warningLight, borderRadius: BorderRadius.circular(20)), child: Text('SYNC', style: AppTextStyles.labelSmall.copyWith(color: AppColors.warning, fontSize: 9))),
              ],
              if (txn.isOffline && !txn.isPendingSync) ...[
                const SizedBox(width: 6),
                Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1), decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(20)), child: Text('OFFLINE', style: AppTextStyles.labelSmall.copyWith(color: AppColors.primaryLight, fontSize: 9))),
              ],
            ]),
          ])),
          Text('${txn.isDebit ? '-' : '+'}${fmt.format(txn.amount)}', style: AppTextStyles.titleMedium.copyWith(color: txn.isDebit ? AppColors.error : AppColors.success)),
        ]),
      ),
    );
  }
}
