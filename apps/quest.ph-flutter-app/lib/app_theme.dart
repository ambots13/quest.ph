
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      colorScheme: ColorScheme.fromSwatch(
        primarySwatch: Colors.indigo,
        accentColor: Colors.cyan,
        backgroundColor: Colors.white,
        cardColor: Colors.grey[50],
        errorColor: Colors.red,
      ).copyWith(
        secondary: Colors.cyan,
      ),
      visualDensity: VisualDensity.adaptivePlatformDensity,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.indigo.shade700, // Darker shade for app bar
        foregroundColor: Colors.white, // White text on app bar
        elevation: 0, // Flat app bar
      ),
      // Define input decoration theme for a cleaner look
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.grey[100],
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.0), // Less rounded corners
          borderSide: BorderSide.none, // No border for a minimalist look
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.0),
          borderSide: BorderSide(color: Colors.indigo.shade700, width: 2.0), // Highlight on focus
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.0),
          borderSide: BorderSide.none,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.indigo.shade700, // Darker shade for primary button
          foregroundColor: Colors.white, // White text on dark button
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.0), // Less rounded corners
          ),
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.indigo.shade700, // Text color for outlined button
          side: BorderSide(color: Colors.indigo.shade700, width: 2.0), // Border color
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.0), // Less rounded corners
          ),
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: Colors.cyan, // Text color for text buttons
        ),
      ),
      textTheme: GoogleFonts.plusJakartaSansTextTheme(ThemeData().textTheme).copyWith(
        headlineLarge: GoogleFonts.plusJakartaSans(fontSize: 40, fontWeight: FontWeight.bold, color: Colors.black87),
        bodyLarge: GoogleFonts.plusJakartaSans(fontSize: 18, color: Colors.grey[700]),
        bodyMedium: GoogleFonts.plusJakartaSans(color: Colors.black54),
      ),
    );
  }
}
