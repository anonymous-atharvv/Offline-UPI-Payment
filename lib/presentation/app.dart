import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'theme/app_theme.dart';
import 'screens/onboarding/splash_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/payment/qr_scan_screen.dart';
import 'screens/payment/payment_detail_screen.dart';
import 'screens/payment/payment_pin_screen.dart';
import 'screens/payment/payment_success_screen.dart';
import 'screens/history/transaction_detail_screen.dart';
import 'screens/profile/profile_screen.dart';
import 'providers/app_providers.dart';

final _router = GoRouter(
  initialLocation: '/splash',
  routes: [
    GoRoute(path: '/splash', builder: (_, __) => const SplashScreen()),
    GoRoute(path: '/home', builder: (_, __) => const HomeScreen()),
    GoRoute(path: '/scan', builder: (_, __) => const QRScanScreen()),
    GoRoute(
      path: '/payment-detail',
      builder: (_, state) => PaymentDetailScreen(extra: state.extra as Map<String, dynamic>),
    ),
    GoRoute(
      path: '/payment-pin',
      builder: (_, state) => PaymentPinScreen(extra: state.extra as Map<String, dynamic>),
    ),
    GoRoute(
      path: '/payment-success',
      builder: (_, state) => PaymentSuccessScreen(extra: state.extra as Map<String, dynamic>),
    ),
    GoRoute(
      path: '/transaction/:id',
      builder: (_, state) => TransactionDetailScreen(txnId: state.pathParameters['id']!),
    ),
    GoRoute(path: '/profile', builder: (_, __) => const ProfileScreen()),
  ],
);

class PayZapApp extends ConsumerWidget {
  const PayZapApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'PayZap',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      routerConfig: _router,
    );
  }
}
