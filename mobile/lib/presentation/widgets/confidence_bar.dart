import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class ConfidenceBar extends StatelessWidget {
  final String label;
  final double percentage;
  final Color activeColor;
  final bool showLabel;
  final double height;

  const ConfidenceBar({
    super.key,
    required this.label,
    required this.percentage,
    required this.activeColor,
    this.showLabel = true,
    this.height = 10.0,
  });

  @override
  Widget build(BuildContext context) {
    final clampedPercent = percentage.clamp(0.0, 100.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showLabel)
          Padding(
            padding: const EdgeInsets.only(bottom: 5.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: appText(size: 12, weight: FontWeight.w700, color: AppColors.ink),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${clampedPercent.toStringAsFixed(1)}%',
                  style: appText(size: 12, weight: FontWeight.w800, color: AppColors.ink),
                ),
              ],
            ),
          ),
        Container(
          height: height,
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.concrete2,
            border: Border.all(color: AppColors.ink.withAlpha(60), width: 1),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Align(
                alignment: Alignment.centerLeft,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.easeOutCubic,
                  width: constraints.maxWidth * (clampedPercent / 100),
                  color: activeColor,
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
