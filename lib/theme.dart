import 'package:material_ui/material_ui.dart';

const deskBg = Color(0xFF0E1014);
const deskSurface = Color(0xFF171A21);
const deskLine = Color(0xFF2C313C);
const deskLime = Color(0xFFD6FF4A);
const deskInk = Color(0xFF142000);
const deskMuted = Color(0xFFA7AEB8);

ThemeData buildDeskTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: deskLime,
    brightness: Brightness.dark,
    dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
    primary: deskLime,
    onPrimary: deskInk,
    surface: deskSurface,
    error: const Color(0xFFFF8D8D),
    onError: const Color(0xFF2A0000),
  );

  final rounded = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(14),
  );

  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: deskBg,
    appBarTheme: const AppBarTheme(
      backgroundColor: deskBg,
      foregroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
    ),
    cardTheme: const CardThemeData(
      color: deskSurface,
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(18)),
        side: BorderSide(color: deskLine),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: const Color(0xFF12141A),
      indicatorColor: deskLime.withValues(alpha: 0.16),
      height: 68,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return TextStyle(
          fontSize: 12,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        );
      }),
    ),
    chipTheme: ChipThemeData(
      side: const BorderSide(color: deskLine),
      selectedColor: deskLime.withValues(alpha: 0.18),
      backgroundColor: deskSurface,
      labelStyle: const TextStyle(
        fontWeight: FontWeight.w600,
        color: Colors.white,
      ),
      secondaryLabelStyle: const TextStyle(
        fontWeight: FontWeight.w700,
        color: deskLime,
      ),
      showCheckmark: false,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: deskSurface,
      labelStyle: const TextStyle(color: deskMuted),
      hintStyle: const TextStyle(color: deskMuted),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: deskLine),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: deskLine),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: deskLime, width: 1.4),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: deskLime,
        foregroundColor: deskInk,
        disabledBackgroundColor: deskLine,
        disabledForegroundColor: deskMuted,
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        shape: rounded,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.white,
        side: const BorderSide(color: deskLine),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        shape: rounded,
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: deskLime,
      foregroundColor: deskInk,
      extendedTextStyle: TextStyle(fontWeight: FontWeight.w700),
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: Color(0xFF2A2E38),
      contentTextStyle: TextStyle(color: Colors.white),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
    ),
    dialogTheme: const DialogThemeData(
      backgroundColor: deskSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(20)),
      ),
    ),
    dividerColor: deskLine,
  );
}
