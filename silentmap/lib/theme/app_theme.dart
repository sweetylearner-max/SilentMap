import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const bg = Color(0xFF0C0C0F);
  static const surface = Color(0xFF13131A);
  static const surface2 = Color(0xFF1A1A24);
  static const border = Color(0x0FFFFFFF);
  static const border2 = Color(0x1AFFFFFF);
  static const textPrimary = Color(0xFFF0F0F5);
  static const textSecondary = Color(0xFF777777);
  static const textDim = Color(0xFF333333);
  static const green = Color(0xFF22D47A);
  static const greenDim = Color(0x1A22D47A);
  static const yellow = Color(0xFFF5C842);
  static const yellowDim = Color(0x1AF5C842);
  static const red = Color(0xFFFF4D4D);
  static const redDim = Color(0x1AFF4D4D);
  static const blue = Color(0xFF4D9FFF);
  static const blueDim = Color(0x1A4D9FFF);

  static ThemeData get dark => ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: bg,
        colorScheme: const ColorScheme.dark(
          primary: green,
          surface: surface,
        ),
        textTheme: GoogleFonts.dmSansTextTheme(ThemeData.dark().textTheme),
      );
}
