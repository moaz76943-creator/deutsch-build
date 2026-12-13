import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_typography.dart';

class AppTheme {
  /// Builds a Material 3 theme that prefers dynamic (Material You) colors
  /// when available, otherwise falls back to the brand seed.
  /// Enhanced for accessibility (TalkBack, contrast, font scaling), dark mode,
  /// smoother animations, and Google Play design quality compliance.
  ///
  /// Font scaling: Fully respects system TextScaler (nonlinear on Android 14+).
  /// Do not clamp or override textScaleFactor. Layouts must reflow at 200%+.
  static ThemeData build({
    required Brightness brightness,
    ColorScheme? dynamicScheme,
    bool highContrast = false,
  }) {
    final isDark = brightness == Brightness.dark;

    final ColorScheme baseScheme = dynamicScheme ??
        ColorScheme.fromSeed(
          seedColor: isDark ? AppColors.primaryDark : AppColors.primary,
          brightness: brightness,
          contrastLevel: highContrast ? 1.0 : 0.0,
          primary: isDark ? AppColors.primaryDark : AppColors.primary,
          secondary: isDark ? AppColors.secondaryDark : AppColors.secondary,
          tertiary: isDark ? AppColors.tertiaryDark : AppColors.tertiary,
          // Improved dark surface hierarchy for better elevation distinction without pure black
          surface: isDark ? const Color(0xFF12151A) : AppColors.lightSurface,
          surfaceContainer: isDark ? const Color(0xFF1B1F25) : const Color(0xFFF8FAFC),
          surfaceContainerHighest: isDark ? const Color(0xFF2A303A) : const Color(0xFFE2E8F0),
          surfaceContainerHigh: isDark ? const Color(0xFF222830) : const Color(0xFFF1F5F9),
          surfaceContainerLow: isDark ? const Color(0xFF181C22) : const Color(0xFFFCFDFE),
          surfaceContainerLowest: isDark ? const Color(0xFF0F1216) : Colors.white,
          background: isDark ? const Color(0xFF0A0E14) : const Color(0xFFF8FAFC),
        );

    // Boost contrast for WCAG AA+/AAA accessibility (TalkBack + low-vision + high-contrast)
    // Dark mode uses slightly elevated surfaces and higher on* luminance for readability
    final adjustedScheme = baseScheme.copyWith(
      onSurface: isDark ? const Color(0xFFF8FAFC) : const Color(0xFF0F172A),
      onSurfaceVariant: isDark ? const Color(0xFFE2E8F0) : const Color(0xFF334155),
      surfaceContainerHighest: isDark ? const Color(0xFF2A303A) : const Color(0xFFE2E8F0),
      surfaceContainerHigh: isDark ? const Color(0xFF222830) : const Color(0xFFF1F5F9),
      outline: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF64748B),
      outlineVariant: isDark ? const Color(0xFF475569) : const Color(0xFF94A3B8),
      primary: isDark ? const Color(0xFFAFC6FF) : AppColors.primary,
      onPrimary: isDark ? const Color(0xFF0A1628) : Colors.white,
      onPrimaryContainer: highContrast ? (isDark ? Colors.black : Colors.white) : baseScheme.onPrimaryContainer,
      primaryContainer: highContrast ? (isDark ? const Color(0xFFAFC6FF) : AppColors.primary) : baseScheme.primaryContainer,
      // Extra boost for high contrast mode
      error: highContrast ? (isDark ? const Color(0xFFFFB4AB) : const Color(0xFFBA1A1A)) : baseScheme.error,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: 'Cairo',
      fontFamilyFallback: AppTypography.fallbackFontFamilies,
      colorScheme: adjustedScheme,
      scaffoldBackgroundColor: adjustedScheme.surface,
      textTheme: _buildTextTheme(adjustedScheme),
      // Larger touch targets (min 48dp) for TalkBack and motor accessibility
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(64, 48),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: isDark ? 1 : 2,
          // Ensure content scales with font size
          textStyle: AppTypography.label.copyWith(fontSize: 14),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 48),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: AppTypography.label.copyWith(fontSize: 14),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 48),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          side: BorderSide(color: adjustedScheme.outline, width: highContrast ? 2 : 1.5),
          textStyle: AppTypography.label.copyWith(fontSize: 14),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.all(12),
        ),
      ),
      cardTheme: CardTheme(
        elevation: isDark ? 1 : 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        color: adjustedScheme.surfaceContainer,
        surfaceTintColor: adjustedScheme.surfaceTint,
        margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        clipBehavior: Clip.antiAlias,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: adjustedScheme.surface,
        foregroundColor: adjustedScheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 3,
        centerTitle: true,
        titleTextStyle: AppTypography.h2.copyWith(
          color: adjustedScheme.onSurface,
          fontWeight: FontWeight.w700,
        ),
        iconTheme: IconThemeData(color: adjustedScheme.onSurface, size: 24),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 72,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        indicatorColor: adjustedScheme.secondaryContainer,
        backgroundColor: adjustedScheme.surfaceContainer,
        elevation: 3,
        shadowColor: adjustedScheme.shadow.withOpacity(0.1),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          return TextStyle(
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected) ? FontWeight.w600 : FontWeight.w500,
            color: states.contains(WidgetState.selected)
                ? adjustedScheme.onSecondaryContainer
                : adjustedScheme.onSurfaceVariant,
          );
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: adjustedScheme.surfaceContainerHighest.withOpacity(0.6),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: adjustedScheme.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: adjustedScheme.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: adjustedScheme.primary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        labelStyle: TextStyle(color: adjustedScheme.onSurfaceVariant),
        hintStyle: TextStyle(color: adjustedScheme.onSurfaceVariant.withOpacity(0.7)),
      ),
      dividerTheme: DividerThemeData(
        color: adjustedScheme.outlineVariant.withOpacity(0.5),
        thickness: 1,
        space: 1,
      ),
      // Smoother page transitions for better perceived performance
      // Zoom transitions provide modern M3 feel and work well with TalkBack focus
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: ZoomPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.linux: ZoomPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: ZoomPageTransitionsBuilder(),
        },
      ),
      visualDensity: VisualDensity.adaptivePlatformDensity,
      // Respect system font scaling for accessibility (no textScaleFactor override)
      // TextScaler is applied automatically; test layouts at max system font size
      materialTapTargetSize: MaterialTapTargetSize.padded,
      splashFactory: InkSparkle.splashFactory, // Modern Material 3 ripple
    );
  }

  static ThemeData get lightTheme => build(brightness: Brightness.light);
  static ThemeData get darkTheme => build(brightness: Brightness.dark);

  static ThemeData get highContrastLightTheme => build(brightness: Brightness.light, highContrast: true);
  static ThemeData get highContrastDarkTheme => build(brightness: Brightness.dark, highContrast: true);

  /// Convenience wrapper that automatically picks dynamic colors when supported.
  static Widget withDynamicColor({
    required Widget Function(ThemeData light, ThemeData dark) builder,
  }) {
    return DynamicColorBuilder(
      builder: (ColorScheme? lightDynamic, ColorScheme? darkDynamic) {
        final light = build(
          brightness: Brightness.light,
          dynamicScheme: lightDynamic,
        );
        final dark = build(
          brightness: Brightness.dark,
          dynamicScheme: darkDynamic,
        );
        return builder(light, dark);
      },
    );
  }

  static TextTheme _buildTextTheme(ColorScheme colorScheme) {
    // Heights chosen to remain readable after nonlinear scaling
    return TextTheme(
      displayLarge: AppTypography.display.copyWith(color: colorScheme.onSurface),
      displayMedium: AppTypography.display.copyWith(
        fontSize: 28,
        color: colorScheme.onSurface,
      ),
      headlineLarge: AppTypography.h1.copyWith(color: colorScheme.onSurface),
      headlineMedium: AppTypography.h2.copyWith(color: colorScheme.onSurface),
      titleLarge: AppTypography.title.copyWith(color: colorScheme.onSurface),
      titleMedium: AppTypography.title.copyWith(
        fontSize: 16,
        color: colorScheme.onSurface,
      ),
      bodyLarge: AppTypography.body.copyWith(color: colorScheme.onSurface),
      bodyMedium: AppTypography.body.copyWith(
        fontSize: 14,
        color: colorScheme.onSurface,
      ),
      labelLarge: AppTypography.label.copyWith(color: colorScheme.onSurface),
      labelMedium: AppTypography.label.copyWith(
        fontSize: 12,
        color: colorScheme.onSurfaceVariant,
      ),
    );
  }
}
