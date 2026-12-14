import 'package:flutter/material.dart';

class Brand {
  static const navy = Color(0xFF0A1F3C);
  static const royal = Color(0xFF1E4FD8);
  static const royalDark = Color(0xFF5B8CFF);
  static const teal = Color(0xFF0FB5A6);
  static const tealDark = Color(0xFF2DD4C6);
  static const green = Color(0xFF0B8F63);
  static const amber = Color(0xFFB45309);
  static const red = Color(0xFFC2263B);
  static const violet = Color(0xFF6D3BD4);
  static const ink = Color(0xFF101828);
  static const muted = Color(0xFF5F6B80);
  static const bg = Color(0xFFF4F6FB);
  static const surface = Color(0xFFFFFFFF);
  static const surface2 = Color(0xFFEEF2F9);
  static const border = Color(0xFFE3E8F1);
}

class AppTheme {
  static ThemeData light() {
    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: Brand.royal,
      onPrimary: Colors.white,
      primaryContainer: Color(0xFFE8EFFF),
      onPrimaryContainer: Color(0xFF102A6E),
      secondary: Brand.teal,
      onSecondary: Color(0xFF04201D),
      secondaryContainer: Color(0xFFE3FAF7),
      onSecondaryContainer: Color(0xFF064E47),
      tertiary: Brand.violet,
      onTertiary: Colors.white,
      error: Brand.red,
      onError: Colors.white,
      errorContainer: Color(0xFFFDECEF),
      onErrorContainer: Color(0xFF7A1020),
      surface: Brand.surface,
      onSurface: Brand.ink,
      surfaceContainerHighest: Color(0xFFF8FAFF),
      outline: Brand.border,
      outlineVariant: Color(0xFFEDF1F7),
      shadow: Color(0x1A0B1E3C),
      scrim: Colors.black,
      inverseSurface: Brand.navy,
      onInverseSurface: Colors.white,
      inversePrimary: Brand.royalDark,
    );
    return _base(scheme, Brand.bg);
  }

  static ThemeData dark() {
    const scheme = ColorScheme(
      brightness: Brightness.dark,
      primary: Brand.royalDark,
      onPrimary: Color(0xFF06153A),
      primaryContainer: Color(0xFF16284D),
      onPrimaryContainer: Color(0xFFD6E3FF),
      secondary: Brand.tealDark,
      onSecondary: Color(0xFF04201D),
      secondaryContainer: Color(0xFF0F3331),
      onSecondaryContainer: Color(0xFF8CEBE2),
      tertiary: Color(0xFFA78BFA),
      onTertiary: Color(0xFF1E1039),
      error: Color(0xFFFB7185),
      onError: Color(0xFF3B0A14),
      errorContainer: Color(0xFF36141C),
      onErrorContainer: Color(0xFFFFC2CB),
      surface: Color(0xFF0D1626),
      onSurface: Color(0xFFEEF3FB),
      surfaceContainerHighest: Color(0xFF101B2E),
      outline: Color(0xFF1D2C45),
      outlineVariant: Color(0xFF162238),
      shadow: Colors.black,
      scrim: Colors.black,
      inverseSurface: Color(0xFFEEF3FB),
      onInverseSurface: Color(0xFF0B1627),
      inversePrimary: Brand.royal,
    );
    return _base(scheme, const Color(0xFF070D18));
  }

  static ThemeData _base(ColorScheme scheme, Color background) {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      fontFamily: 'Inter',
      splashFactory: InkSparkle.splashFactory,
      visualDensity: VisualDensity.standard,
    );
    final ink = scheme.onSurface;
    final muted = scheme.brightness == Brightness.dark ? const Color(0xFFA4B1C6) : Brand.muted;

    final text = base.textTheme.apply(fontFamily: 'Inter', bodyColor: ink, displayColor: ink).copyWith(
      displayLarge: TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 46, height: 1.05, fontWeight: FontWeight.w800, letterSpacing: -1.8, color: ink),
      displayMedium: TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 36, height: 1.1, fontWeight: FontWeight.w800, letterSpacing: -1.3, color: ink),
      displaySmall: TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 30, height: 1.15, fontWeight: FontWeight.w800, letterSpacing: -0.9, color: ink),
      headlineMedium: TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 24, height: 1.2, fontWeight: FontWeight.w800, letterSpacing: -0.6, color: ink),
      headlineSmall: TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 20, height: 1.25, fontWeight: FontWeight.w700, letterSpacing: -0.4, color: ink),
      titleLarge: TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 17, height: 1.3, fontWeight: FontWeight.w700, letterSpacing: -0.25, color: ink),
      titleMedium: TextStyle(fontFamily: 'Inter', fontSize: 14.5, height: 1.35, fontWeight: FontWeight.w600, color: ink),
      titleSmall: TextStyle(fontFamily: 'Inter', fontSize: 13, height: 1.35, fontWeight: FontWeight.w600, color: ink),
      bodyLarge: TextStyle(fontSize: 14.5, height: 1.6, color: ink),
      bodyMedium: TextStyle(fontSize: 13.2, height: 1.55, color: muted),
      bodySmall: TextStyle(fontSize: 11.6, height: 1.5, color: muted),
      labelLarge: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
      labelMedium: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: muted),
    );

    return base.copyWith(
      textTheme: text,
      dividerColor: scheme.outline,
      dividerTheme: DividerThemeData(color: scheme.outline, thickness: 1, space: 1),
      cardTheme: CardThemeData(
        color: scheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: scheme.outline),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        toolbarHeight: 68,
        foregroundColor: ink,
        titleTextStyle: text.titleLarge,
        iconTheme: IconThemeData(color: muted, size: 20),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surface,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 13),
        hintStyle: TextStyle(color: muted.withValues(alpha: 0.8), fontSize: 13),
        labelStyle: TextStyle(color: muted, fontSize: 13),
        prefixIconColor: muted,
        suffixIconColor: muted,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(11), borderSide: BorderSide(color: scheme.outline)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(11), borderSide: BorderSide(color: scheme.outline)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(11), borderSide: BorderSide(color: scheme.primary, width: 1.4)),
        errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(11), borderSide: BorderSide(color: scheme.error)),
        focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(11), borderSide: BorderSide(color: scheme.error, width: 1.4)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          minimumSize: const Size(0, 44),
          textStyle: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
          padding: const EdgeInsets.symmetric(horizontal: 18),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: ink,
          minimumSize: const Size(0, 44),
          side: BorderSide(color: scheme.outline),
          textStyle: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
          padding: const EdgeInsets.symmetric(horizontal: 16),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: scheme.primary,
          textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: muted,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: scheme.surfaceContainerHighest,
        side: BorderSide.none,
        labelStyle: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: muted),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 68,
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: scheme.primaryContainer,
        labelTextStyle: WidgetStateProperty.resolveWith((states) => TextStyle(
              fontSize: 10.5,
              fontWeight: states.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500,
              color: states.contains(WidgetState.selected) ? scheme.primary : muted,
            )),
        iconTheme: WidgetStateProperty.resolveWith((states) => IconThemeData(
              size: 21,
              color: states.contains(WidgetState.selected) ? scheme.primary : muted,
            )),
      ),
      drawerTheme: DrawerThemeData(backgroundColor: scheme.surface, surfaceTintColor: Colors.transparent),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: scheme.brightness == Brightness.dark ? const Color(0xFF14233C) : Brand.navy,
        contentTextStyle: const TextStyle(color: Colors.white, fontSize: 12.5),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        insetPadding: const EdgeInsets.all(16),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(color: Brand.navy, borderRadius: BorderRadius.circular(7)),
        textStyle: const TextStyle(color: Colors.white, fontSize: 11.5),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: scheme.primary),
    );
  }
}

extension AppContext on BuildContext {
  ColorScheme get scheme => Theme.of(this).colorScheme;
  TextTheme get texts => Theme.of(this).textTheme;
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
  Color get softSurface => isDark ? const Color(0xFF142035) : Brand.surface2;
  Color get line => isDark ? const Color(0xFF1D2C45) : Brand.border;
  Color get muted => isDark ? const Color(0xFFA4B1C6) : Brand.muted;
  double get width => MediaQuery.sizeOf(this).width;
  bool get compact => MediaQuery.sizeOf(this).width < 760;
  bool get medium => MediaQuery.sizeOf(this).width < 1050;
}
