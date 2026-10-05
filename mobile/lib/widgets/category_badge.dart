import 'package:flutter/material.dart';
import '../models/waste_guide_model.dart';

class CategoryBadge extends StatelessWidget {
  final String className;
  final bool isLarge;

  const CategoryBadge({
    super.key,
    required this.className,
    this.isLarge = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = WasteGuideCategory.getColorForClass(className);
    final icon = WasteGuideCategory.getIconForClass(className);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isLarge ? 16 : 10,
        vertical: isLarge ? 8 : 5,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color.withAlpha(50),
            color.withAlpha(25),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: color.withAlpha(100), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: color.withAlpha(30),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            icon,
            style: TextStyle(fontSize: isLarge ? 18 : 14),
          ),
          const SizedBox(width: 6),
          Text(
            className.toUpperCase(),
            style: TextStyle(
              fontSize: isLarge ? 14 : 11,
              fontWeight: FontWeight.bold,
              color: color,
              letterSpacing: 0.8,
            ),
          ),
        ],
      ),
    );
  }
}
