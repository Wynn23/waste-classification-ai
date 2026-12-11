import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Panel datar pengganti glassmorphism lama. Nama kelas dipertahankan agar
/// pemanggil lama tetap kompatibel; semua efek gradasi/blur diabaikan.
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Color? backgroundColor;
  final Color? borderColor;
  final double borderRadius;
  final VoidCallback? onTap;
  final Gradient? gradient;
  final bool enableBlur;

  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16.0),
    this.margin,
    this.backgroundColor,
    this.borderColor,
    this.borderRadius = 18.0,
    this.onTap,
    this.gradient,
    this.enableBlur = false,
  });

  @override
  Widget build(BuildContext context) {
    return AppPanel(
      padding: padding ?? const EdgeInsets.all(16),
      margin: margin,
      color: backgroundColor ?? AppColors.panel,
      onTap: onTap,
      child: child,
    );
  }
}
