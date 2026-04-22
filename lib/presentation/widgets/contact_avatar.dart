import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../data/models/contact_model.dart';

class ContactAvatar extends StatelessWidget {
  final ContactModel contact;
  final double size;
  final VoidCallback? onTap;
  const ContactAvatar({super.key, required this.contact, this.size = 52, this.onTap});

  static Widget addButton({VoidCallback? onTap}) => GestureDetector(
    onTap: onTap,
    child: Column(children: [
      Container(width: 52, height: 52, decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.border, width: 1.5, style: BorderStyle.solid)),
        child: const Center(child: Icon(Icons.add_rounded, color: AppColors.textTertiary, size: 26))),
      const SizedBox(height: 6),
      Text('Add', style: AppTextStyles.labelSmall.copyWith(color: AppColors.textTertiary)),
    ]),
  );

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Column(children: [
      Container(width: size, height: size, decoration: BoxDecoration(color: Color(contact.colorValue).withOpacity(0.15), borderRadius: BorderRadius.circular(size * 0.35), border: Border.all(color: Color(contact.colorValue).withOpacity(0.4), width: 1.5)),
        child: Center(child: Text(contact.initials, style: TextStyle(color: Color(contact.colorValue), fontSize: size * 0.32, fontWeight: FontWeight.w800, fontFamily: 'DMSans')))),
      const SizedBox(height: 6),
      SizedBox(width: size + 10, child: Text(contact.name.split(' ').first, style: AppTextStyles.labelSmall.copyWith(color: AppColors.textSecondary), overflow: TextOverflow.ellipsis, textAlign: TextAlign.center)),
    ]),
  );
}
