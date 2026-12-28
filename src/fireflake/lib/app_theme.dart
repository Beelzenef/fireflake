import 'package:flutter/material.dart';

abstract final class AppTheme {
  static const surface = Color(0xffd4d0c8);
  static const selection = Color(0xff000080);
  static const border = Color(0xff808080);

  static ThemeData get classic {
    const square = RoundedRectangleBorder();
    const fieldBorder = OutlineInputBorder(
      borderRadius: BorderRadius.zero,
      borderSide: BorderSide(color: border),
    );
    final scheme = ColorScheme.fromSeed(
      seedColor: selection,
      primary: selection,
      surface: surface,
      onSurface: Colors.black,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: surface,
      dividerColor: border,
      appBarTheme: const AppBarTheme(
        backgroundColor: surface,
        foregroundColor: Colors.black,
        elevation: 0,
        shape: Border(bottom: BorderSide(color: border)),
      ),
      cardTheme: const CardThemeData(
        color: surface,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: border),
        ),
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: surface,
        shape: square,
      ),
      drawerTheme: const DrawerThemeData(
        backgroundColor: surface,
        shape: square,
      ),
      inputDecorationTheme: const InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: fieldBorder,
        enabledBorder: fieldBorder,
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(color: selection, width: 2),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: surface,
          foregroundColor: Colors.black,
          shape: const RoundedRectangleBorder(
            side: BorderSide(color: border),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: selection,
          shape: square,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(shape: square),
      ),
    );
  }
}
