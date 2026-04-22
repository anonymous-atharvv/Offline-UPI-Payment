import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});
  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _logoCtrl;
  late final AnimationController _barCtrl;
  late final AnimationController _ringCtrl;
  late final Animation<double> _logoScale;
  late final Animation<double> _logoOpacity;
  late final Animation<double> _barWidth;
  late final Animation<double> _ringScale;
  late final Animation<double> _ringOpacity;

  @override
  void initState() {
    super.initState();
    _logoCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _barCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 2200));
    _ringCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 2000))..repeat();

    _logoScale = CurvedAnimation(parent: _logoCtrl, curve: Curves.elasticOut).drive(Tween(begin: 0.5, end: 1.0));
    _logoOpacity = CurvedAnimation(parent: _logoCtrl, curve: Curves.easeIn).drive(Tween(begin: 0.0, end: 1.0));
    _barWidth = CurvedAnimation(parent: _barCtrl, curve: Curves.easeInOut).drive(Tween(begin: 0.0, end: 1.0));
    _ringScale = CurvedAnimation(parent: _ringCtrl, curve: Curves.easeOut).drive(Tween(begin: 0.8, end: 2.0));
    _ringOpacity = CurvedAnimation(parent: _ringCtrl, curve: Curves.easeOut).drive(Tween(begin: 0.6, end: 0.0));

    Future.delayed(const Duration(milliseconds: 300), () {
      _logoCtrl.forward();
      _barCtrl.forward();
    });

    Future.delayed(const Duration(milliseconds: 3200), () {
      if (mounted) context.go('/home');
    });
  }

  @override
  void dispose() {
    _logoCtrl.dispose();
    _barCtrl.dispose();
    _ringCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Animated Logo
            AnimatedBuilder(
              animation: Listenable.merge([_logoCtrl, _ringCtrl]),
              builder: (_, __) => Stack(
                alignment: Alignment.center,
                children: [
                  // Pulse ring
                  Opacity(
                    opacity: _ringOpacity.value,
                    child: Transform.scale(
                      scale: _ringScale.value,
                      child: Container(
                        width: 120, height: 120,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.primary.withOpacity(0.4), width: 2),
                        ),
                      ),
                    ),
                  ),
                  // Logo card
                  Opacity(
                    opacity: _logoOpacity.value,
                    child: Transform.scale(
                      scale: _logoScale.value,
                      child: Container(
                        width: 100, height: 100,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [AppColors.primary, AppColors.secondary],
                          ),
                          borderRadius: BorderRadius.circular(28),
                          boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.5), blurRadius: 40, spreadRadius: 0, offset: const Offset(0, 10))],
                        ),
                        child: const Center(
                          child: Text('⚡', style: TextStyle(fontSize: 44)),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),

            // App name
            AnimatedBuilder(
              animation: _logoCtrl,
              builder: (_, __) => Opacity(
                opacity: _logoOpacity.value,
                child: Transform.translate(
                  offset: Offset(0, 20 * (1 - _logoOpacity.value)),
                  child: Column(
                    children: [
                      Text('PayZap', style: AppTextStyles.displayMedium.copyWith(color: AppColors.textPrimary, letterSpacing: -1)),
                      const SizedBox(height: 8),
                      Text(
                        'OFFLINE · SECURE · INSTANT',
                        style: AppTextStyles.labelSmall.copyWith(color: AppColors.primaryLight, letterSpacing: 3),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 80),

            // Progress bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 60),
              child: Column(
                children: [
                  AnimatedBuilder(
                    animation: _barCtrl,
                    builder: (_, __) => ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: _barWidth.value,
                        backgroundColor: AppColors.surfaceVariant,
                        valueColor: const AlwaysStoppedAnimation(AppColors.primary),
                        minHeight: 3,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'INITIALIZING SECURE VAULT...',
                    style: AppTextStyles.labelSmall.copyWith(color: AppColors.textDisabled),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
