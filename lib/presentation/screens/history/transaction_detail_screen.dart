import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../providers/app_providers.dart';

class TransactionDetailScreen extends ConsumerWidget {
  final String txnId;
  const TransactionDetailScreen({super.key, required this.txnId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final txns = ref.watch(transactionsProvider);
    final txn = txns.firstWhere((t) => t.id == txnId, orElse: () => txns.first);
    final fmt = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 2);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(child: Column(children: [
        Padding(padding: const EdgeInsets.fromLTRB(20, 16, 20, 0), child: Row(children: [
          IconButton(onPressed: () => context.go('/home'), icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textPrimary)),
          Text('Transaction Detail', style: AppTextStyles.headlineMedium),
        ])),
        Expanded(child: ListView(padding: const EdgeInsets.all(20), children: [
          Container(padding: const EdgeInsets.all(24), decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(24), border: Border.all(color: AppColors.border)), child: Column(children: [
            Container(width: 72, height: 72, decoration: BoxDecoration(color: txn.isDebit ? AppColors.errorLight : AppColors.successLight, borderRadius: BorderRadius.circular(24)), child: Center(child: Text(txn.isDebit ? '⬆️' : '⬇️', style: const TextStyle(fontSize: 32)))),
            const SizedBox(height: 14),
            Text(fmt.format(txn.amount), style: AppTextStyles.amountLarge.copyWith(color: txn.isDebit ? AppColors.error : AppColors.success)),
            const SizedBox(height: 6),
            Text(txn.counterpartyName, style: AppTextStyles.titleLarge),
            const SizedBox(height: 10),
            Container(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7), decoration: BoxDecoration(color: txn.isSuccess ? AppColors.successLight : AppColors.warningLight, borderRadius: BorderRadius.circular(20)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Container(width: 7, height: 7, decoration: BoxDecoration(shape: BoxShape.circle, color: txn.isSuccess ? AppColors.success : AppColors.warning)),
                const SizedBox(width: 7),
                Text(txn.status, style: AppTextStyles.labelLarge.copyWith(color: txn.isSuccess ? AppColors.success : AppColors.warning)),
              ])),
          ])),
          const SizedBox(height: 16),
          Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.border)),
            child: Column(children: [
              ...[
                ('Transaction ID', txn.txnId, true),
                ('Date & Time', '${txn.timestamp.day}/${txn.timestamp.month}/${txn.timestamp.year} ${txn.timestamp.hour}:${txn.timestamp.minute.toString().padLeft(2, '0')}', false),
                (txn.isDebit ? 'Paid To' : 'Received From', txn.counterpartyVpa, true),
                ('Note', txn.note.isEmpty ? 'No note' : txn.note, false),
                ('Payment Method', txn.method.replaceAll('_', ' '), false),
                ('Category', txn.category ?? 'Others', false),
                if (txn.referenceNumber != null) ('Reference No.', txn.referenceNumber!, true),
              ].map((r) => Padding(padding: const EdgeInsets.symmetric(vertical: 10), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(r.$1, style: AppTextStyles.bodySmall),
                const Spacer(),
                Flexible(child: GestureDetector(
                  onTap: r.$3 ? () { Clipboard.setData(ClipboardData(text: r.$2.toString())); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${r.$1} copied!'), backgroundColor: AppColors.success, behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)))); } : null,
                  child: Text(r.$2.toString(), style: AppTextStyles.labelLarge.copyWith(fontFamily: r.$3 ? 'SpaceMono' : 'DMSans', fontSize: r.$3 ? 11 : 13, color: r.$3 ? AppColors.primaryLight : AppColors.textPrimary), textAlign: TextAlign.right, overflow: TextOverflow.ellipsis),
                )),
              ]))),
              if (txn.isOffline && !txn.isSuccess) ...[
                const Divider(color: AppColors.border),
                const SizedBox(height: 8),
                Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: AppColors.warningLight, borderRadius: BorderRadius.circular(14)),
                  child: Text('📡 This transaction was made offline and is pending sync. It will be synced automatically when internet is available.', style: AppTextStyles.bodySmall.copyWith(color: AppColors.warning, height: 1.6))),
              ],
            ]),
          ),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(child: OutlinedButton.icon(icon: const Icon(Icons.share_outlined), label: const Text('Share'), onPressed: () {})),
            const SizedBox(width: 12),
            Expanded(child: ElevatedButton(onPressed: () => context.go('/payment-detail', extra: {'vpa': txn.counterpartyVpa, 'name': txn.counterpartyName, 'amount': 0.0, 'note': ''}), child: const Text('Pay Again'))),
          ]),
        ])),
      ])),
    );
  }
}
