import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../widgets/app_svg.dart';

class AppTheme {
  // Refined Teal & Union Fintech Palette
  static const Color primaryTeal = Color(0xFF0D9488);
  static const Color primaryTealDark = Color(0xFF0F766E);
  static const Color primaryGreen = primaryTeal;
  static const Color primaryGreenDark = primaryTealDark;
  static const Color accentBlue = Color(0xFF2563EB);
  static const Color accentCyan = Color(0xFF0891B2);
  static const Color goldenAmber = Color(0xFFD97706);
  static const Color slateDark = Color(0xFF0F172A);
  static const Color slateCard = Color(0xFF161E2E);
  static const Color slateLight = Color(0xFFF1F5F9);
  static const Color slateBorder = Color(0xFFE2E8F0);

  // Status Colors
  static const Color statusPassed = Color(0xFF0D9488);
  static const Color statusPending = Color(0xFFD97706);
  static const Color statusFlagged = Color(0xFFDC2626);
  static const Color statusActive = Color(0xFF0D9488);

  // Currency & Date Formatters
  static final NumberFormat _currencyFormatter =
      NumberFormat.currency(symbol: 'Le ', decimalDigits: 2);
  static final NumberFormat _integerFormatter = NumberFormat('#,##0');

  static String formatLeones(double amount) {
    return _currencyFormatter.format(amount);
  }

  static String formatNumber(int count) {
    return _integerFormatter.format(count);
  }

  static String formatDate(DateTime date) {
    return DateFormat('MMM dd, yyyy • HH:mm').format(date);
  }

  static String formatDateOnly(DateTime date) {
    return DateFormat('dd MMM yyyy').format(date);
  }

  static ActionIconThemeData get _svgActionIcons {
    return ActionIconThemeData(
      backButtonIconBuilder: (context) => const AppSvg(AppSvgIcon.arrowLeft, size: 20),
      closeButtonIconBuilder: (context) => const AppSvg(AppSvgIcon.close, size: 20),
      drawerButtonIconBuilder: (context) => const AppSvg(AppSvgIcon.menu, size: 20),
      endDrawerButtonIconBuilder: (context) => const AppSvg(AppSvgIcon.menu, size: 20),
    );
  }

  // Light Theme
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      actionIconTheme: _svgActionIcons,
      colorScheme: const ColorScheme.light(
        primary: primaryGreen,
        onPrimary: Colors.white,
        secondary: accentBlue,
        onSecondary: Colors.white,
        tertiary: goldenAmber,
        surface: Colors.white,
        onSurface: Color(0xFF0F172A),
        surfaceContainerHighest: slateLight,
        error: statusFlagged,
      ),
      scaffoldBackgroundColor: const Color(0xFFF8FAFC),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 1,
        shadowColor: const Color(0x120F172A),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: Color(0xFF0F172A),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        indicatorColor: primaryGreen.withValues(alpha: 0.14),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: primaryGreen,
            );
          }
          return const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Color(0xFF64748B),
          );
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primaryGreen, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: statusFlagged),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryGreen,
          foregroundColor: Colors.white,
          minimumSize: const Size(64, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  // Dark Theme
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      actionIconTheme: _svgActionIcons,
      colorScheme: const ColorScheme.dark(
        primary: Color(0xFF14B8A6),
        onPrimary: Colors.black,
        secondary: Color(0xFF2DD4BF),
        onSecondary: Colors.black,
        tertiary: goldenAmber,
        surface: Color(0xFF161E2E),
        onSurface: Color(0xFFF8FAFC),
        surfaceContainerHighest: Color(0xFF273244),
        error: Color(0xFFF87171),
      ),
      scaffoldBackgroundColor: const Color(0xFF0B1120),
      cardTheme: CardThemeData(
        color: const Color(0xFF161E2E),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFF273244)),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF161E2E),
        foregroundColor: Color(0xFFF8FAFC),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: const Color(0xFF161E2E),
        surfaceTintColor: Colors.transparent,
        indicatorColor: const Color(0xFF14B8A6).withValues(alpha: 0.18),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Color(0xFF14B8A6),
            );
          }
          return const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Color(0xFF94A3B8),
          );
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF0F172A),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF273244)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF273244)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF14B8A6), width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFF87171)),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF14B8A6),
          foregroundColor: Colors.black,
          minimumSize: const Size(64, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
