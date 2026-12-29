import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_palette.dart';

ThemeData buildAppTheme([
  String fontFamily = 'Vazirmatn',
  AppPalette palette = AppPalette.blue,
]) {
  final scheme = ColorScheme.fromSeed(seedColor: palette.primary).copyWith(
    primary: palette.primary,
    onPrimary: Colors.white,
    primaryContainer: palette.soft,
    onPrimaryContainer: palette.primary,
    secondaryContainer: palette.soft,
    onSecondaryContainer: palette.primary,
    surface: palette.background,
    onSurface: palette.text,
    onSurfaceVariant: palette.textMuted,
    surfaceContainerLowest: Colors.white,
    surfaceContainerLow: Colors.white,
    surfaceContainer: Colors.white,
    surfaceContainerHigh: Colors.white,
    surfaceContainerHighest: palette.soft,
    outline: palette.schemeOutline,
    outlineVariant: palette.outline,
    error: palette.expense,
  );

  final base = ThemeData(
    useMaterial3: true,
    extensions: [palette],
    colorScheme: scheme,
    fontFamily: fontFamily,
    // Vazirmatn and Sahel have no «←».
    fontFamilyFallback: const ['Estedad'],
    scaffoldBackgroundColor: palette.background,
  );
  final textTheme = base.textTheme.apply(
    bodyColor: palette.text,
    displayColor: palette.text,
  );

  OutlineInputBorder inputBorder(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: color, width: width),
      );
  final buttonShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(16),
  );
  final buttonText = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w700,
  );

  return base.copyWith(
    textTheme: textTheme,
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      foregroundColor: palette.text,
      elevation: 0,
      scrolledUnderElevation: 0,
      systemOverlayStyle: SystemUiOverlayStyle.dark,
      titleTextStyle: TextStyle(
        fontFamily: fontFamily,
        fontSize: 19,
        fontWeight: FontWeight.w700,
        color: palette.text,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      indicatorColor: palette.soft,
      height: 72,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected)
              ? palette.primary
              : palette.textMuted,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return TextStyle(
          fontFamily: fontFamily,
          fontSize: 11,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
          color: selected ? palette.primary : palette.textMuted,
        );
      }),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: inputBorder(palette.outline),
      enabledBorder: inputBorder(palette.outline),
      disabledBorder: inputBorder(palette.divider),
      focusedBorder: inputBorder(palette.primary, 1.6),
      errorBorder: inputBorder(palette.expense),
      focusedErrorBorder: inputBorder(palette.expense, 1.6),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 48),
        shape: buttonShape,
        textStyle: buttonText,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 48),
        shape: buttonShape,
        textStyle: buttonText,
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? palette.soft
              : Colors.white,
        ),
        side: WidgetStatePropertyAll(
          BorderSide(color: palette.outline),
        ),
        shape: WidgetStatePropertyAll(buttonShape),
        textStyle: WidgetStatePropertyAll(buttonText),
      ),
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: Colors.white,
      selectedColor: palette.soft,
      side: BorderSide(color: palette.outline),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    tabBarTheme: TabBarThemeData(
      labelColor: palette.primary,
      unselectedLabelColor: palette.textMuted,
      indicatorColor: palette.primary,
      indicatorSize: TabBarIndicatorSize.label,
      dividerColor: palette.outline,
      labelStyle: buttonText,
      unselectedLabelStyle: TextStyle(fontFamily: fontFamily, fontSize: 14),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: palette.text,
      shape: buttonShape,
    ),
    dividerTheme: DividerThemeData(
      color: palette.divider,
      thickness: 1,
      space: 1,
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: palette.primary,
    ),
  );
}
