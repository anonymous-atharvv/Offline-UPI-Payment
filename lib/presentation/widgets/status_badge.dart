import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';

class StatusBadge extends StatelessWidget {
  final bool isOnline;
  const StatusBadge({super.key, required this.isOnline});
  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
    TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.4, end: 1.0),
      duration: const Duration(milliseconds: 800),
      builder: (_, v, __) => Container(width: 8, height: 8, decoration: BoxDecoration(shape: BoxShape.circle, color: (isOnline ? AppColors.success : AppColors.warning).withOpacity(v))),
    ),
    const SizedBox(width: 6),
    Text(isOnline ? 'ONLINE' : 'OFFLINE MODE', style: AppTextStyles.labelSmall.copyWith(color: isOnline ? AppColors.success : AppColors.warning)),
  ]);
}
