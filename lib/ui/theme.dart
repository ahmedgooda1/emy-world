import 'package:flutter/material.dart';

import '../core/palette.dart';

ThemeData emyTheme() {
  final ColorScheme scheme = ColorScheme.fromSeed(
    seedColor: EmyColors.rose,
    brightness: Brightness.light,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: EmyColors.page,
    fontFamily: 'Tajawal',
    splashFactory: InkSparkle.splashFactory,
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: EmyColors.rose,
        foregroundColor: Colors.white,
        textStyle: const TextStyle(
          fontFamily: 'Tajawal',
          fontWeight: FontWeight.w700,
          fontSize: 16,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: EmyColors.inkSoft),
    ),
  );
}
