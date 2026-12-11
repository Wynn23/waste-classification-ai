import 'package:flutter/material.dart';
import '../../domain/entities/waste_guide_category.dart';
import '../theme/app_theme.dart';

class CategoryBadge extends StatelessWidget {
  final String className;
  final bool isLarge;
  final bool showIndoName;

  const CategoryBadge({
    super.key,
    required this.className,
    this.isLarge = false,
    this.showIndoName = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = WasteGuideCategory.getColorForClass(className);
    final label = showIndoName
        ? WasteGuideCategory.getIndoNameForClass(className)
        : className;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isLarge ? 10 : 7,
        vertical: isLarge ? 5 : 3,
      ),
      decoration: BoxDecoration(
        color: AppColors.panel,
        border: Border.all(color: AppColors.ink, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: isLarge ? 8 : 6, height: isLarge ? 8 : 6, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: appText(
              size: isLarge ? 12 : 10,
              weight: FontWeight.w800,
              color: AppColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}
