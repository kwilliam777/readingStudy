import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Brand Colors - Deep Greens & Warm Browns
  static const Color primaryGreen = Color(0xFF2E4F4F);
  static const Color secondaryGreen = Color(0xFF0E8388);
  static const Color lightBackground = Color(0xFFF9F7F3);
  static const Color darkBackground = Color(0xFF1E1E1E);
  static const Color warmBrown = Color(0xFF8D7B68);
  
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryGreen,
        primary: primaryGreen,
        secondary: secondaryGreen,
        tertiary: warmBrown,
        background: lightBackground,
        surface: Colors.white,
      ),
      scaffoldBackgroundColor: lightBackground,
      textTheme: GoogleFonts.notoSansTextTheme().copyWith(
        displayLarge: GoogleFonts.notoSans(color: primaryGreen, fontWeight: FontWeight.bold),
        titleLarge: GoogleFonts.notoSans(color: primaryGreen, fontWeight: FontWeight.w600),
        bodyLarge: GoogleFonts.notoSans(color: Colors.black87),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: lightBackground,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: primaryGreen),
        titleTextStyle: GoogleFonts.notoSans(color: primaryGreen, fontSize: 20, fontWeight: FontWeight.bold),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: primaryGreen,
        foregroundColor: Colors.white,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Colors.white,
        selectedItemColor: primaryGreen,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
      cardTheme: CardTheme(
        color: Colors.white,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        brightness: Brightness.dark,
        seedColor: secondaryGreen,
        primary: secondaryGreen,
        secondary: primaryGreen,
        tertiary: warmBrown,
        background: darkBackground,
        surface: const Color(0xFF2C2C2C),
      ),
      scaffoldBackgroundColor: darkBackground,
      textTheme: GoogleFonts.notoSansTextTheme(ThemeData.dark().textTheme).copyWith(
        displayLarge: GoogleFonts.notoSans(color: Colors.white, fontWeight: FontWeight.bold),
        titleLarge: GoogleFonts.notoSans(color: Colors.white, fontWeight: FontWeight.w600),
        bodyLarge: GoogleFonts.notoSans(color: Colors.white70),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: darkBackground,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: Colors.white),
        titleTextStyle: GoogleFonts.notoSans(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Color(0xFF2C2C2C),
        selectedItemColor: secondaryGreen,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
      ),
    );
  }
}
