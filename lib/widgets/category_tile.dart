import 'package:flutter/material.dart';
import '../core/colors.dart';
import '../core/theme.dart';
import '../models/category.dart';

IconData categoryIconData(String iconName) {
  switch (iconName) {
    case 'hill_star':
      return Icons.landscape_outlined;
    case 'lotus':
      return Icons.spa_outlined;
    case 'flame':
      return Icons.local_fire_department_outlined;
    case 'trishul':
      return Icons.bolt_outlined;
    case 'lamp':
      return Icons.light_mode_outlined;
    case 'sun':
      return Icons.wb_sunny_outlined;
    default:
      return Icons.auto_awesome_outlined;
  }
}

class CategoryTile extends StatelessWidget {
  const CategoryTile({
    super.key,
    required this.category,
    required this.onTap,
  });

  final Category category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        child: Container(
          constraints: const BoxConstraints(minHeight: 104),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
            border: Border.all(color: colors.border),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(
                categoryIconData(category.icon),
                color: colors.icon,
                size: 26,
              ),
              const SizedBox(height: 10),
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category.title.te,
                    style: TextStyle(
                      fontFamily: 'NotoSansTelugu',
                      fontSize: 15,
                      height: 1.4,
                      fontWeight: FontWeight.w700,
                      color: colors.text,
                    ),
                  ),
                  Text(
                    category.title.en,
                    style: TextStyle(
                      fontFamily: 'NotoSansTelugu',
                      fontSize: 12,
                      height: 1.3,
                      color: colors.muted,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
