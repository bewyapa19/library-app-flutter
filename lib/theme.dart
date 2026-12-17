import 'package:material_ui/material_ui.dart';

/// โทนสีขาว + แดงเลือดหมู
const maroon = Color(0xFF7A1424);
const maroonDark = Color(0xFF560C18);
const maroonTint = Color(0xFFF6DADF);
const maroonSoft = Color(0xFFFBF1F2);
const maroonLine = Color(0xFFE8CDD1);
const inkColor = Color(0xFF2A1316);
const muteColor = Color(0xFF6E5357);

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: maroon).copyWith(
    primary: maroon,
    onPrimary: Colors.white,
    primaryContainer: maroonTint,
    onPrimaryContainer: maroonDark,
    secondary: maroonDark,
    surface: Colors.white,
    onSurface: inkColor,
    error: const Color(0xFFB3261E),
  );
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(12));
  return ThemeData(
    useMaterial3: true,
    fontFamily: 'IBMPlexSansThai',
    colorScheme: scheme,
    scaffoldBackgroundColor: Colors.white,
    appBarTheme: const AppBarTheme(
      backgroundColor: maroon,
      foregroundColor: Colors.white,
      elevation: 0,
      titleTextStyle: TextStyle(
          fontFamily: 'IBMPlexSansThai', fontSize: 20, fontWeight: FontWeight.w600, color: Colors.white),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: maroonSoft,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: maroonLine)),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: maroon, width: 2)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: maroon,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(52),
        shape: shape,
        textStyle: const TextStyle(fontFamily: 'IBMPlexSansThai', fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: maroon,
        minimumSize: const Size.fromHeight(52),
        side: const BorderSide(color: maroon, width: 1.5),
        shape: shape,
        textStyle: const TextStyle(fontFamily: 'IBMPlexSansThai', fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(foregroundColor: maroon)),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
          side: const BorderSide(color: maroonLine), borderRadius: BorderRadius.circular(14)),
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: maroonTint,
      surfaceTintColor: Colors.transparent,
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: maroon,
      foregroundColor: Colors.white,
      elevation: 0,
      focusElevation: 0,
      hoverElevation: 0,
      highlightElevation: 0,
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    dividerTheme: const DividerThemeData(color: maroonLine),
  );
}
