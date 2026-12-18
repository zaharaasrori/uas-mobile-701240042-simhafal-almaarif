
import 'package:flutter/material.dart';

const sage = Color(0xFF6B8F71);
const cream = Color(0xFFFAF6EC);

ThemeData temaSimahfal() {
  final scheme = ColorScheme.fromSeed(
    seedColor: sage,
  ).copyWith(
    surface: cream,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: cream,
    appBarTheme: const AppBarTheme(
      backgroundColor: cream,
    ),
    cardTheme: const CardThemeData(
      color: Colors.white,
    ),
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(),
      filled: true,
      fillColor: Colors.white,
    ),
  );
}
