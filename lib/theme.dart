import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

abstract final class C {
  static const bg = Color(0xFF0B0C0E);
  static const card = Color(0xFF141719);
  static const nav = Color(0xFF0E1012);
  static const border = Color(0xFF2B3033);
  static const track = Color(0xFF2A3033);
  static const chip = Color(0xFF202427);
  static const selected = Color(0xFF293136);
  static const text = Color(0xFFF2F4F5);
  static const muted = Color(0xFFA2ABB0);
  static const faint = Color(0xFF727D83);
  static const bar = Color(0xFF89989E);
  static const green = Color(0xFF78D9AC);
  static const dimGreen = Color(0xFF53655D);
  static const orange = Color(0xFFE8B56A);
}

const fontFamily = 'Manrope';

/// Подключает Manrope, если файл положили в assets/fonts.
/// Без него приложение работает на системном шрифте.
Future<void> loadAppFont() async {
  try {
    final data = await rootBundle.load('assets/fonts/Manrope.ttf');
    await (FontLoader(fontFamily)..addFont(Future.value(data))).load();
  } on FlutterError {
    // Шрифта нет в сборке.
  }
}

TextStyle ts(double size, {Color color = C.text, int weight = 500}) => TextStyle(
      fontFamily: fontFamily,
      fontSize: size,
      color: color,
      height: 1.3,
      fontWeight: FontWeight.values[(weight ~/ 100) - 1],
      fontVariations: [FontVariation('wght', weight.toDouble())],
    );

ThemeData appTheme() => ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: C.bg,
      fontFamily: fontFamily,
      colorScheme: const ColorScheme.dark(primary: C.green, surface: C.card),
      bottomSheetTheme: const BottomSheetThemeData(backgroundColor: C.card),
    );
