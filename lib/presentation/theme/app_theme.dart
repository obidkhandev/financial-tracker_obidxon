import 'package:flutter/material.dart';

class AppTheme {
  static ThemeData light() {
    final base = ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal), useMaterial3: true);
    return base.copyWith(
      appBarTheme: const AppBarTheme(centerTitle: true),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(shape: CircleBorder()),
      cardTheme: const CardThemeData(margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6)),
    );
  }

  static ThemeData dark() {
    final base = ThemeData.dark(useMaterial3: true).copyWith(
      colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal, brightness: Brightness.dark),
    );
    return base.copyWith(
      appBarTheme: const AppBarTheme(centerTitle: true),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(shape: CircleBorder()),
      cardTheme: const CardThemeData(margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6)),
    );
  }
}

