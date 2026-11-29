import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Palet material sorting-station: lantai beton, tinta hijau-gelap,
/// kuning sinyal untuk aksi, dan warna material sebagai kode fungsional.
class AppColors {
  static const ink = Color(0xFF17231E);
  static const inkSoft = Color(0xFF47554D);
  static const concrete = Color(0xFFDADCD3);
  static const concrete2 = Color(0xFFCCD0C6);
  static const panel = Color(0xFFFBFBF7);
  static const line = Color(0xFFA9B0A6);
  static const signal = Color(0xFFF2B233);
  static const signalDeep = Color(0xFFC98F12);
  static const brick = Color(0xFFB93B25);

  static const organic = Color(0xFF2E7D4F);
  static const plastic = Color(0xFFC98A00);
  static const paper = Color(0xFF2F6FB0);
  static const metal = Color(0xFF5E6A66);
  static const glass = Color(0xFF1F7F7D);
}

/// Satu keluarga huruf: Archivo (grotesque signage).
TextStyle appText({
  double? size,
  FontWeight weight = FontWeight.w400,
  Color color = AppColors.ink,
  double? height,
  double? letterSpacing,
  TextDecoration? decoration,
}) {
  return GoogleFonts.archivo(
    fontSize: size ?? 14,
    fontWeight: weight,
    color: color,
    height: height,
    letterSpacing: letterSpacing,
    decoration: decoration,
  );
}

ThemeData buildAppTheme() {
  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: AppColors.concrete,
  );

  final textTheme = GoogleFonts.archivoTextTheme(base.textTheme).apply(
    bodyColor: AppColors.ink,
    displayColor: AppColors.ink,
  );

  const zero = RoundedRectangleBorder(borderRadius: BorderRadius.zero);

  return base.copyWith(
    textTheme: textTheme,
    colorScheme: const ColorScheme.light(
      primary: AppColors.ink,
      onPrimary: AppColors.panel,
      secondary: AppColors.signal,
      onSecondary: AppColors.ink,
      surface: AppColors.panel,
      onSurface: AppColors.ink,
      error: AppColors.brick,
      onError: AppColors.panel,
      outline: AppColors.line,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.concrete,
      foregroundColor: AppColors.ink,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: appText(size: 17, weight: FontWeight.w800),
    ),
    dividerColor: AppColors.line,
    dividerTheme: const DividerThemeData(color: AppColors.line, thickness: 1.5, space: 1.5),
    iconTheme: const IconThemeData(color: AppColors.ink),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.panel,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      hintStyle: appText(size: 13, color: AppColors.inkSoft.withAlpha(150)),
      labelStyle: appText(size: 12, weight: FontWeight.w700, color: AppColors.inkSoft),
      floatingLabelStyle: appText(size: 12, weight: FontWeight.w700, color: AppColors.ink),
      border: const OutlineInputBorder(
        borderRadius: BorderRadius.zero,
        borderSide: BorderSide(color: AppColors.ink, width: 1.5),
      ),
      enabledBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.zero,
        borderSide: BorderSide(color: AppColors.ink, width: 1.5),
      ),
      focusedBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.zero,
        borderSide: BorderSide(color: AppColors.ink, width: 2),
      ),
      errorBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.zero,
        borderSide: BorderSide(color: AppColors.brick, width: 1.5),
      ),
      focusedErrorBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.zero,
        borderSide: BorderSide(color: AppColors.brick, width: 2),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.signal,
        foregroundColor: AppColors.ink,
        disabledBackgroundColor: AppColors.concrete2,
        disabledForegroundColor: AppColors.inkSoft.withAlpha(160),
        elevation: 0,
        shadowColor: Colors.transparent,
        shape: zero,
        textStyle: appText(size: 15, weight: FontWeight.w800),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.ink,
        side: const BorderSide(color: AppColors.ink, width: 2),
        shape: zero,
        textStyle: appText(size: 14, weight: FontWeight.w700),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.ink,
        textStyle: appText(size: 14, weight: FontWeight.w700),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.ink,
      contentTextStyle: appText(size: 13, color: AppColors.panel),
      behavior: SnackBarBehavior.floating,
      shape: zero,
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: AppColors.ink),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: AppColors.panel,
      selectedColor: AppColors.ink,
      side: const BorderSide(color: AppColors.ink, width: 1.5),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      labelStyle: appText(size: 12, weight: FontWeight.w700),
    ),
  );
}

/// Panel datar dengan garis tinta 2px; bayangan offset hanya dipakai
/// pada modul utama (baki pemindaian), bukan di semua kartu.
class AppPanel extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final Color color;
  final bool hardShadow;
  final VoidCallback? onTap;

  const AppPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin,
    this.color = AppColors.panel,
    this.hardShadow = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (onTap == null) {
      return Container(
        margin: margin,
        decoration: BoxDecoration(
          color: color,
          border: Border.all(color: AppColors.ink, width: 2),
          boxShadow: hardShadow
              ? const [
                  BoxShadow(color: AppColors.ink, offset: Offset(8, 8), blurRadius: 0),
                ]
              : null,
        ),
        child: Padding(padding: padding, child: child),
      );
    }

    return Container(
      margin: margin,
      child: Material(
        color: color,
        child: InkWell(
          onTap: onTap,
          splashColor: AppColors.signal.withAlpha(70),
          highlightColor: AppColors.signal.withAlpha(35),
          child: Container(
            decoration: BoxDecoration(border: Border.all(color: AppColors.ink, width: 2)),
            child: Padding(padding: padding, child: child),
          ),
        ),
      ),
    );
  }
}

class AppPrimaryButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool loading;

  const AppPrimaryButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    return Opacity(
      opacity: enabled ? 1 : 0.6,
      child: Material(
        color: enabled ? AppColors.signal : AppColors.concrete2,
        child: InkWell(
          onTap: enabled ? onPressed : null,
          splashColor: AppColors.ink.withAlpha(30),
          highlightColor: AppColors.ink.withAlpha(15),
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.ink, width: 2),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (loading)
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.ink),
                  )
                else if (icon != null)
                  Icon(icon, size: 20, color: AppColors.ink),
                if (loading || icon != null) const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: appText(size: 15, weight: FontWeight.w800),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AppSecondaryButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final Color? foreground;

  const AppSecondaryButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.foreground,
  });

  @override
  Widget build(BuildContext context) {
    final fg = foreground ?? AppColors.ink;
    return Material(
      color: AppColors.panel,
      child: InkWell(
        onTap: onPressed,
        splashColor: AppColors.ink.withAlpha(20),
        highlightColor: AppColors.ink.withAlpha(10),
        child: Container(
          decoration: BoxDecoration(border: Border.all(color: fg, width: 2)),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) Icon(icon, size: 18, color: fg),
              if (icon != null) const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: appText(size: 14, weight: FontWeight.w800, color: fg),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AppTag extends StatelessWidget {
  final String label;
  final Color color;
  final bool solid;

  const AppTag({
    super.key,
    required this.label,
    this.color = AppColors.ink,
    this.solid = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: solid ? color : AppColors.panel,
        border: Border.all(color: color, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!solid) ...[
            Container(width: 6, height: 6, color: color),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: appText(
              size: 11,
              weight: FontWeight.w800,
              color: solid ? AppColors.panel : AppColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}

class AppSectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? trailing;

  const AppSectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: appText(size: 20, weight: FontWeight.w800, height: 1.05, letterSpacing: -0.4)),
              if (subtitle != null) ...[
                const SizedBox(height: 4),
                Text(subtitle!, style: appText(size: 12, color: AppColors.inkSoft, height: 1.4)),
              ],
            ],
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}

class AppStatusBadge extends StatelessWidget {
  final bool online;
  final String label;

  const AppStatusBadge({super.key, required this.online, required this.label});

  @override
  Widget build(BuildContext context) {
    final color = online ? AppColors.organic : AppColors.brick;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(border: Border.all(color: color, width: 1.5)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 6, height: 6, color: color),
          const SizedBox(width: 6),
          Text(label, style: appText(size: 10, weight: FontWeight.w800, color: color)),
        ],
      ),
    );
  }
}

class AppEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;

  const AppEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(border: Border.all(color: AppColors.line, width: 2)),
              child: Icon(icon, color: AppColors.inkSoft, size: 24),
            ),
            const SizedBox(height: 14),
            Text(title, textAlign: TextAlign.center, style: appText(size: 16, weight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text(
              message,
              textAlign: TextAlign.center,
              style: appText(size: 12, color: AppColors.inkSoft, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}
