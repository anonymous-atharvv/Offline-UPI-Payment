import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../providers/app_providers.dart';
import '../../../widgets/contact_avatar.dart';

class PayTab extends ConsumerStatefulWidget {
  const PayTab({super.key});
  @override
  ConsumerState<PayTab> createState() => _PayTabState();
}
class _PayTabState extends ConsumerState<PayTab> with SingleTickerProviderStateMixin {
  late final TabController _tc;
  final _vpaCtrl = TextEditingController();
  final _searchCtrl = TextEditingController();
  String _search = '';
  @override
  void initState() {
    super.initState();
    _tc = TabController(length: 3, vsync: this);
    _searchCtrl.addListener(() => setState(() => _search = _searchCtrl.text));
  }
  @override
  void dispose() { _tc.dispose(); _vpaCtrl.dispose(); _searchCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final contacts = ref.watch(contactsProvider);
    final isOnline = ref.watch(isOnlineProvider);
    final user = ref.watch(userProvider);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(padding: const EdgeInsets.fromLTRB(20,8,20,0), child: Text('Send Money', style: AppTextStyles.headlineLarge)),
      const SizedBox(height: 16),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Container(
          decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16)),
          padding: const EdgeInsets.all(4),
          child: TabBar(
            controller: _tc,
            indicator: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(13)),
            labelColor: Colors.white, unselectedLabelColor: AppColors.textTertiary,
            labelStyle: AppTextStyles.labelLarge, dividerColor: Colors.transparent,
            tabs: const [Tab(text: '📷 Scan'), Tab(text: '✏️ UPI ID'), Tab(text: '👥 Contacts')],
          ),
        ),
      ),
      const SizedBox(height: 16),
      Expanded(child: TabBarView(controller: _tc, children: [
        // SCAN QR
        ListView(padding: const EdgeInsets.symmetric(horizontal: 20), children: [
          GestureDetector(
            onTap: () => context.go('/scan'),
            child: Container(height: 200, decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.05), border: Border.all(color: AppColors.primary, width: 1.5), borderRadius: BorderRadius.circular(24)),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Icon(Icons.qr_code_scanner_rounded, size: 72, color: AppColors.primary),
                const SizedBox(height: 16),
                Text('Tap to Scan QR Code', style: AppTextStyles.titleLarge.copyWith(color: AppColors.primaryLight)),
                const SizedBox(height: 6),
                Text('Works offline · BharatQR · UPI QR', style: AppTextStyles.bodySmall),
              ]),
            ),
          ),
          const SizedBox(height: 16),
          Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: AppColors.warningLight, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.warning.withOpacity(0.3))),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [const Text('⚡', style: TextStyle(fontSize: 16)), const SizedBox(width: 8), Text(isOnline ? 'Online Mode' : 'Offline Mode Active', style: AppTextStyles.labelLarge.copyWith(color: AppColors.warning))]),
              const SizedBox(height: 8),
              Text(isOnline ? 'Payments processed in real-time via UPI.' : 'Queued via USSD (*99#). Offline limit: ₹${user?.offlineLimit.toStringAsFixed(0) ?? "2000"}. Auto-syncs on internet restore.', style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary, height: 1.6)),
            ]),
          ),
        ]),
        // UPI ID
        ListView(padding: const EdgeInsets.symmetric(horizontal: 20), children: [
          Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.border)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Enter UPI ID', style: AppTextStyles.bodySmall.copyWith(letterSpacing: 1, fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              TextField(controller: _vpaCtrl, keyboardType: TextInputType.emailAddress, style: AppTextStyles.titleLarge.copyWith(fontFamily: 'SpaceMono'), decoration: const InputDecoration(hintText: 'name@bank', border: InputBorder.none, filled: false, contentPadding: EdgeInsets.zero)),
            ]),
          ),
          const SizedBox(height: 20),
          ElevatedButton(onPressed: () {
            final vpa = _vpaCtrl.text.trim();
            if (!vpa.contains('@')) { ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: const Text('Enter valid UPI ID'), backgroundColor: AppColors.error, behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)))); return; }
            context.go('/payment-detail', extra: {'vpa': vpa, 'name': vpa.split('@').first, 'amount': 0.0, 'note': ''});
          }, child: const Text('Proceed to Pay')),
        ]),
        // CONTACTS
        Column(children: [
          Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: TextField(controller: _searchCtrl, decoration: const InputDecoration(prefixIcon: Icon(Icons.search_rounded, color: AppColors.textTertiary), hintText: 'Search contacts...'))),
          const SizedBox(height: 8),
          Expanded(child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: contacts.where((c) => c.name.toLowerCase().contains(_search.toLowerCase()) || c.vpa.toLowerCase().contains(_search.toLowerCase())).length,
            itemBuilder: (_, i) {
              final filtered = contacts.where((c) => c.name.toLowerCase().contains(_search.toLowerCase()) || c.vpa.toLowerCase().contains(_search.toLowerCase())).toList();
              final c = filtered[i];
              return ListTile(contentPadding: const EdgeInsets.symmetric(vertical: 4), leading: ContactAvatar(contact: c, size: 46), title: Text(c.name, style: AppTextStyles.titleMedium), subtitle: Text(c.vpa, style: AppTextStyles.bodySmall.copyWith(fontFamily: 'SpaceMono', fontSize: 11)), trailing: c.isMerchant ? Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), decoration: BoxDecoration(color: AppColors.warningLight, borderRadius: BorderRadius.circular(20)), child: Text('MERCHANT', style: AppTextStyles.labelSmall.copyWith(color: AppColors.warning))) : null, onTap: () => context.go('/payment-detail', extra: {'vpa': c.vpa, 'name': c.name, 'amount': 0.0, 'note': ''}));
            },
          )),
        ]),
      ])),
    ]);
  }
}
