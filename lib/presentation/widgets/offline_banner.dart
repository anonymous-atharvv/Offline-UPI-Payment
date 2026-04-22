import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';

class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key});
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity, padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 20),
    color: AppColors.warningLight,
    child: Row(children: [
      const Text('📡', style: TextStyle(fontSize: 14)),
      const SizedBox(width: 8),
      Expanded(child: Text('Offline mode · Payments via USSD · Will sync when online', style: AppTextStyles.labelSmall.copyWith(color: AppColors.warning))),
    ]),
  );
}
