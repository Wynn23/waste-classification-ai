import 'package:flutter/material.dart';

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
            padding: const EdgeInsets.only(bottom: 6.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFCBD5E1),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: activeColor.withAlpha(30),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${clampedPercent.toStringAsFixed(1)}%',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: activeColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        Container(
          height: height,
          width: double.infinity,
          decoration: BoxDecoration(
            color: const Color(0xFF1E3348),
            borderRadius: BorderRadius.circular(height / 2),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Stack(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 800),
                    curve: Curves.easeOutCubic,
                    width: constraints.maxWidth * (clampedPercent / 100),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          activeColor.withAlpha(180),
                          activeColor,
                          activeColor.withAlpha(220),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(height / 2),
                      boxShadow: [
                        BoxShadow(
                          color: activeColor.withAlpha(100),
                          blurRadius: 8,
                          offset: const Offset(0, 1),
                        ),
                        BoxShadow(
                          color: activeColor.withAlpha(40),
                          blurRadius: 16,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
