import 'package:flutter/material.dart';

/// Semantic colour tokens. Screens use these names, never raw hex values.
class AppTheme {
  static const Color bg = Color(0xFFF5F6F2);
  static const Color card = Color(0xFFFFFFFF);
  static const Color surface = card;
  static const Color textPrimary = Color(0xFF171A18);
  static const Color textSecondary = Color(0xFF5F655C);
  static const Color divider = Color(0xFFE5E8E1);
  static const Color outline = Color(0xFF868C82);

  /// Fills only, under dark text or on a dark track. 1.3:1 on white.
  static const Color lime = Color(0xFFB7F34A);

  /// Emphasis on light surfaces: selected chips, headings, dark buttons.
  static const Color accent = textPrimary;

  static const Color panel = Color(0xFF202521);
  static const Color onPanel = Color(0xFFFFFFFF);
  static const Color onPanelMuted = Color(0xFFC9CEC5);
  static const Color emptyTrack = Color(0xFF3B423C);

  static const Color success = Color(0xFF3F6212);
  static const Color error = Color(0xFFD94B45);
  static const Color errorText = Color(0xFFBF3A34);

  static ThemeData get light {
    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: textPrimary,
      onPrimary: Colors.white,
      secondary: lime,
      onSecondary: textPrimary,
      error: errorText,
      onError: Colors.white,
      surface: card,
      onSurface: textPrimary,
      onSurfaceVariant: textSecondary,
      outline: outline,
      outlineVariant: divider,
    );
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(14));
    final button = barlow(fontSize: 16, fontWeight: FontWeight.w600);
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Barlow',
      colorScheme: scheme,
      scaffoldBackgroundColor: bg,
      dividerColor: divider,
      splashFactory: InkRipple.splashFactory,
      textTheme: TextTheme(
        displaySmall: barlow(fontSize: 32, fontWeight: FontWeight.w700, height: 1.1),
        headlineSmall: barlow(fontSize: 26, fontWeight: FontWeight.w600, height: 1.15),
        titleLarge: barlow(fontSize: 26, fontWeight: FontWeight.w600),
        titleMedium: barlow(fontSize: 18, fontWeight: FontWeight.w600),
        bodyLarge: barlow(fontSize: 16),
        bodyMedium: barlow(fontSize: 15),
        bodySmall: barlow(fontSize: 13, color: textSecondary),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: barlow(fontSize: 24, fontWeight: FontWeight.w600),
        iconTheme: const IconThemeData(color: textPrimary),
      ),
      cardTheme: CardThemeData(
        color: card,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: divider),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: lime,
          foregroundColor: textPrimary,
          disabledBackgroundColor: divider,
          disabledForegroundColor: textSecondary,
          minimumSize: const Size(64, 52),
          shape: shape,
          textStyle: button,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: textPrimary,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size(64, 52),
          shape: shape,
          textStyle: button,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: card,
          foregroundColor: textPrimary,
          side: const BorderSide(color: outline),
          minimumSize: const Size(64, 52),
          shape: shape,
          textStyle: button,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: textPrimary,
          minimumSize: const Size(48, 48),
          textStyle: barlow(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: card,
        border: _border(outline),
        enabledBorder: _border(outline),
        focusedBorder: _border(textPrimary, 2),
        errorBorder: _border(errorText, 2),
        focusedErrorBorder: _border(errorText, 2),
        errorStyle: barlow(fontSize: 13, color: errorText),
        labelStyle: barlow(fontSize: 15, color: textSecondary),
        hintStyle: barlow(fontSize: 15, color: textSecondary),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? lime : Colors.white,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? panel : outline,
        ),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: panel,
        contentTextStyle: barlow(fontSize: 15, color: Colors.white),
        actionTextColor: lime,
      ),
      dialogTheme: const DialogThemeData(backgroundColor: card),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: bg,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: card,
        surfaceTintColor: Colors.transparent,
        indicatorColor: lime,
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(
            color: s.contains(WidgetState.selected) ? textPrimary : textSecondary,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (s) => barlow(
            fontSize: 12,
            fontWeight: s.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500,
            color: s.contains(WidgetState.selected) ? textPrimary : textSecondary,
          ),
        ),
      ),
    );
  }

  static OutlineInputBorder _border(Color c, [double w = 1]) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: c, width: w),
  );
}

/// Barlow with fixed-width figures, bundled so it works offline.
TextStyle barlow({
  double? fontSize,
  FontWeight? fontWeight,
  Color? color = AppTheme.textPrimary,
  double? letterSpacing,
  double? height,
}) => TextStyle(
  fontFamily: 'Barlow',
  fontSize: fontSize,
  fontWeight: fontWeight,
  color: color,
  letterSpacing: letterSpacing,
  height: height,
  fontFeatures: const [FontFeature.tabularFigures()],
);
