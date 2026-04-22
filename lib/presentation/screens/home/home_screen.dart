import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../providers/app_providers.dart';
import '../../widgets/balance_card.dart';
import '../../widgets/quick_action_button.dart';
import '../../widgets/transaction_tile.dart';
import '../../widgets/contact_avatar.dart';
import '../../widgets/offline_banner.dart';
import '../../widgets/status_badge.dart';
import '../payment/qr_scan_screen.dart';
import 'tabs/pay_tab.dart';
import 'tabs/history_tab.dart';
import 'tabs/analytics_tab.dart';
import 'tabs/profile_tab.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});
  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with TickerProviderStateMixin {
  int _tab = 0;
  late final AnimationController _fabCtrl;
  late final PageController _pageCtrl;

  @override
  void initState() {
    super.initState();
    _fabCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
    _pageCtrl = PageController(initialPage: 0);
    _fabCtrl.forward();
  }

  @override
  void dispose() {
    _fabCtrl.dispose();
    _pageCtrl.dispose();
    super.dispose();
  }

  void _setTab(int i) {
    setState(() => _tab = i);
    _pageCtrl.animateToPage(i, duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
  }

  static const _tabs = [
    _NavItem('🏠', 'Home'),
    _NavItem('⚡', 'Pay'),
    _NavItem('📋', 'History'),
    _NavItem('📊', 'Insights'),
    _NavItem('👤', 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    final isOnline = ref.watch(isOnlineProvider);
    final pendingCount = ref.watch(pendingSyncCountProvider);

    // Auto-sync when coming online
    ref.listen(isOnlineProvider, (prev, next) {
      if (next && !(prev ?? true)) {
        ref.read(transactionsProvider.notifier).syncAll();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('🔄 Syncing offline transactions...'),
            backgroundColor: AppColors.primary,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
        );
      }
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Top status bar
            _TopBar(isOnline: isOnline, pendingCount: pendingCount),

            // Offline banner
            if (!isOnline) const OfflineBanner(),

            // Page content
            Expanded(
              child: PageView(
                controller: _pageCtrl,
                onPageChanged: (i) => setState(() => _tab = i),
                physics: const NeverScrollableScrollPhysics(),
                children: const [
                  _HomeTab(),
                  PayTab(),
                  HistoryTab(),
                  AnalyticsTab(),
                  ProfileTab(),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _BottomNav(currentTab: _tab, onTap: _setTab, tabs: _tabs),
    );
  }
}

// ── HOME TAB ─────────────────────────────────────────────────
class _HomeTab extends ConsumerWidget {
  const _HomeTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userProvider);
    final txns = ref.watch(transactionsProvider);
    final contacts = ref.watch(contactsProvider);
    final isOnline = ref.watch(isOnlineProvider);

    if (user == null) return const Center(child: CircularProgressIndicator());

    final greeting = _greeting();
    final firstName = user.name.split(' ').first;

    return RefreshIndicator(
      color: AppColors.primary,
      backgroundColor: AppColors.surface,
      onRefresh: () async {
        if (isOnline) ref.read(transactionsProvider.notifier).syncAll();
        await Future.delayed(const Duration(seconds: 1));
      },
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [
          const SizedBox(height: 8),

          // Greeting
          Text('$greeting,', style: AppTextStyles.bodyMedium),
          const SizedBox(height: 2),
          Text('$firstName 👋', style: AppTextStyles.headlineLarge),
          const SizedBox(height: 20),

          // Balance card
          BalanceCard(user: user),
          const SizedBox(height: 20),

          // Quick actions
          Row(
            children: [
              QuickActionButton(icon: '⬆️', label: 'Send', onTap: () => context.go('/scan')),
              const SizedBox(width: 12),
              QuickActionButton(icon: '⬇️', label: 'Receive', onTap: () => _showReceiveQR(context, ref)),
              const SizedBox(width: 12),
              QuickActionButton(icon: '🔁', label: 'Request', onTap: () => _showRequestMoney(context)),
              const SizedBox(width: 12),
              QuickActionButton(icon: '✂️', label: 'Split', onTap: () => _showSplitBill(context)),
            ],
          ),
          const SizedBox(height: 24),

          // Favourites
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Favourites', style: AppTextStyles.titleMedium),
              TextButton(
                onPressed: () {},
                child: Text('Manage', style: AppTextStyles.bodySmall.copyWith(color: AppColors.primaryLight)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 80,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: contacts.where((c) => c.isFavorite).length + 1,
              separatorBuilder: (_, __) => const SizedBox(width: 16),
              itemBuilder: (ctx, i) {
                final favs = contacts.where((c) => c.isFavorite).toList();
                if (i == favs.length) {
                  return ContactAvatar.addButton(onTap: () => _showAddContact(context, ref));
                }
                final c = favs[i];
                return ContactAvatar(
                  contact: c,
                  onTap: () => context.go('/payment-detail', extra: {'vpa': c.vpa, 'name': c.name, 'amount': 0.0, 'note': ''}),
                );
              },
            ),
          ),
          const SizedBox(height: 24),

          // Recent transactions
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Recent', style: AppTextStyles.titleMedium),
              TextButton(
                onPressed: () {},
                child: Text('See all', style: AppTextStyles.bodySmall.copyWith(color: AppColors.primaryLight)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...txns.take(5).map((t) => TransactionTile(
            txn: t,
            onTap: () => context.go('/transaction/${t.id}'),
          )),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good Morning';
    if (h < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  void _showReceiveQR(BuildContext ctx, WidgetRef ref) {
    final user = ref.read(userProvider);
    if (user == null) return;
    showModalBottomSheet(
      context: ctx,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (_) => _ReceiveQRSheet(user: user),
    );
  }

  void _showRequestMoney(BuildContext ctx) {
    showModalBottomSheet(
      context: ctx,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (_) => const _RequestMoneySheet(),
    );
  }

  void _showSplitBill(BuildContext ctx) {
    showModalBottomSheet(
      context: ctx,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (_) => const _SplitBillSheet(),
    );
  }

  void _showAddContact(BuildContext ctx, WidgetRef ref) {
    showModalBottomSheet(
      context: ctx,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (_) => _AddContactSheet(ref: ref),
    );
  }
}

// ── RECEIVE QR SHEET ──────────────────────────────────────────
class _ReceiveQRSheet extends StatelessWidget {
  final dynamic user;
  const _ReceiveQRSheet({required this.user});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(99))),
          const SizedBox(height: 20),
          Text('Receive Money', style: AppTextStyles.headlineMedium),
          const SizedBox(height: 4),
          Text('Share your QR to receive payments', style: AppTextStyles.bodySmall),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
            child: Image.network(
              'https://api.qrserver.com/v1/create-qr-code/?size=200x200&data=upi://pay?pa=${user.vpa}&pn=${user.name}&cu=INR',
              width: 200, height: 200,
              errorBuilder: (_, __, ___) => Container(
                width: 200, height: 200, color: Colors.white,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.qr_code, size: 80, color: Color(0xFF1a1a2e)),
                    const SizedBox(height: 8),
                    Text(user.vpa, style: const TextStyle(color: Color(0xFF1a1a2e), fontSize: 11)),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(user.vpa, style: AppTextStyles.titleMedium.copyWith(color: AppColors.primaryLight)),
          Text(user.name, style: AppTextStyles.bodySmall),
          const SizedBox(height: 24),
          Row(children: [
            Expanded(child: ElevatedButton.icon(icon: const Icon(Icons.share), label: const Text('Share QR'), onPressed: () => Navigator.pop(context))),
            const SizedBox(width: 12),
            Expanded(child: OutlinedButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))),
          ]),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

// ── REQUEST MONEY SHEET ───────────────────────────────────────
class _RequestMoneySheet extends StatefulWidget {
  const _RequestMoneySheet();
  @override
  State<_RequestMoneySheet> createState() => _RequestMoneySheetState();
}
class _RequestMoneySheetState extends State<_RequestMoneySheet> {
  final _amtCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: 28, right: 28, top: 28, bottom: MediaQuery.of(context).viewInsets.bottom + 28),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(width: 40, height: 4, margin: const EdgeInsets.only(bottom: 20, left: 120), decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(99))),
        Text('Request Money', style: AppTextStyles.headlineMedium),
        const SizedBox(height: 20),
        TextField(controller: _amtCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Amount (₹)', prefixText: '₹ '), style: AppTextStyles.bodyLarge),
        const SizedBox(height: 12),
        TextField(controller: _noteCtrl, decoration: const InputDecoration(labelText: 'Note (optional)'), style: AppTextStyles.bodyMedium),
        const SizedBox(height: 20),
        ElevatedButton(
          onPressed: () {
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: const Text('💰 Request link generated & copied!'), backgroundColor: AppColors.success, behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))));
          },
          child: const Text('Generate Request Link'),
        ),
      ]),
    );
  }
}

// ── SPLIT BILL SHEET ──────────────────────────────────────────
class _SplitBillSheet extends StatefulWidget {
  const _SplitBillSheet();
  @override
  State<_SplitBillSheet> createState() => _SplitBillSheetState();
}
class _SplitBillSheetState extends State<_SplitBillSheet> {
  final _amtCtrl = TextEditingController();
  int _people = 2;

  double get _perPerson {
    final amt = double.tryParse(_amtCtrl.text) ?? 0;
    return _people > 0 ? amt / _people : 0;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: 28, right: 28, top: 28, bottom: MediaQuery.of(context).viewInsets.bottom + 28),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(width: 40, height: 4, margin: const EdgeInsets.only(bottom: 20, left: 120), decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(99))),
        Text('Split Bill', style: AppTextStyles.headlineMedium),
        const SizedBox(height: 20),
        TextField(controller: _amtCtrl, keyboardType: TextInputType.number, onChanged: (_) => setState(() {}), decoration: const InputDecoration(labelText: 'Total Amount (₹)'), style: AppTextStyles.amountMedium.copyWith(fontSize: 24)),
        const SizedBox(height: 16),
        Row(children: [
          Text('Split between:', style: AppTextStyles.bodyMedium),
          const Spacer(),
          IconButton(onPressed: () => setState(() => _people = (_people - 1).clamp(2, 20)), icon: const Icon(Icons.remove_circle_outline, color: AppColors.primary)),
          Text('$_people', style: AppTextStyles.titleLarge),
          IconButton(onPressed: () => setState(() => _people = (_people + 1).clamp(2, 20)), icon: const Icon(Icons.add_circle_outline, color: AppColors.primary)),
        ]),
        if (_amtCtrl.text.isNotEmpty)
          Container(
            padding: const EdgeInsets.all(16), margin: const EdgeInsets.only(top: 12),
            decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.primary.withOpacity(0.3))),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('Each person pays:', style: AppTextStyles.bodyMedium),
              Text('₹${_perPerson.toStringAsFixed(2)}', style: AppTextStyles.amountMedium.copyWith(fontSize: 22, color: AppColors.primaryLight)),
            ]),
          ),
        const SizedBox(height: 20),
        ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('Send Split Requests')),
      ]),
    );
  }
}

// ── ADD CONTACT SHEET ─────────────────────────────────────────
class _AddContactSheet extends StatefulWidget {
  final WidgetRef ref;
  const _AddContactSheet({required this.ref});
  @override
  State<_AddContactSheet> createState() => _AddContactSheetState();
}
class _AddContactSheetState extends State<_AddContactSheet> {
  final _nameCtrl = TextEditingController();
  final _vpaCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: 28, right: 28, top: 28, bottom: MediaQuery.of(context).viewInsets.bottom + 28),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 40, height: 4, margin: const EdgeInsets.only(bottom: 20), decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(99))),
        Text('Add Contact', style: AppTextStyles.headlineMedium),
        const SizedBox(height: 20),
        TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Full Name'), style: AppTextStyles.bodyLarge),
        const SizedBox(height: 12),
        TextField(controller: _vpaCtrl, decoration: const InputDecoration(labelText: 'UPI ID (name@bank)', hintText: 'e.g. john@oksbi'), style: AppTextStyles.bodyMedium),
        const SizedBox(height: 12),
        TextField(controller: _phoneCtrl, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Phone (optional)'), style: AppTextStyles.bodyMedium),
        const SizedBox(height: 20),
        Row(children: [
          Expanded(child: ElevatedButton(
            onPressed: () {
              if (_nameCtrl.text.isEmpty || !_vpaCtrl.text.contains('@')) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: const Text('Enter valid name & UPI ID'), backgroundColor: AppColors.error, behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))));
                return;
              }
              // Add contact via provider
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: const Text('✅ Contact saved!'), backgroundColor: AppColors.success, behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))));
            },
            child: const Text('Save Contact'),
          )),
          const SizedBox(width: 12),
          Expanded(child: OutlinedButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel'))),
        ]),
      ]),
    );
  }
}

// ── TOP BAR ───────────────────────────────────────────────────
class _TopBar extends StatelessWidget {
  final bool isOnline;
  final int pendingCount;
  const _TopBar({required this.isOnline, required this.pendingCount});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(children: [
        StatusBadge(isOnline: isOnline),
        const Spacer(),
        if (pendingCount > 0)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: AppColors.warningLight, border: Border.all(color: AppColors.warning.withOpacity(0.4)), borderRadius: BorderRadius.circular(20)),
            child: Text('$pendingCount pending sync', style: AppTextStyles.labelSmall.copyWith(color: AppColors.warning)),
          ),
        const SizedBox(width: 12),
        const Icon(Icons.notifications_none_rounded, color: AppColors.textSecondary, size: 24),
      ]),
    );
  }
}

// ── BOTTOM NAV ────────────────────────────────────────────────
class _NavItem {
  final String icon;
  final String label;
  const _NavItem(this.icon, this.label);
}

class _BottomNav extends StatelessWidget {
  final int currentTab;
  final void Function(int) onTap;
  final List<_NavItem> tabs;
  const _BottomNav({required this.currentTab, required this.onTap, required this.tabs});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: List.generate(tabs.length, (i) {
              final selected = i == currentTab;
              return Expanded(
                child: GestureDetector(
                  onTap: () => onTap(i),
                  behavior: HitTestBehavior.opaque,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Text(tabs[i].icon, style: TextStyle(fontSize: 22, color: selected ? null : AppColors.textDisabled.withOpacity(0.0))),
                      const SizedBox(height: 2),
                      Text(
                        tabs[i].label,
                        style: AppTextStyles.labelSmall.copyWith(
                          color: selected ? AppColors.primaryLight : AppColors.textDisabled,
                          fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                          fontSize: 10,
                        ),
                      ),
                    ]),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
