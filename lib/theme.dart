// Design system: 60-30-10 neutrals + one teal scale, semantic pills only.
// Matches Fahim's approved standard (ui_ux_design_rules skill).
import 'package:material_ui/material_ui.dart';

class Palette {
  // Light
  static const lightBg = Color(0xFFF6F7F6);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightInk = Color(0xFF17211D);
  static const lightSecondary = Color(0xFF5C6B64);
  static const lightHairline = Color(0xFFE4E8E5);
  static const tealTint = Color(0xFFE6F2F0);
  static const tealTint2 = Color(0xFFCCE5E0);
  static const teal = Color(0xFF0F766E);
  static const tealPressed = Color(0xFF115E59);

  // Dark: designed surface, not an inversion. Deep teal-tinted ground,
  // clear tonal steps for elevation, luminous but never neon teal.
  static const darkBg = Color(0xFF0B1310);
  static const darkSurface = Color(0xFF14201B);
  static const darkSurface2 = Color(0xFF1C2C25);
  static const darkSurface3 = Color(0xFF24382F);
  static const darkInk = Color(0xFFEDF5F1);
  static const darkSecondary = Color(0xFFA7BDB2);
  static const darkHairline = Color(0xFF2B3F35);
  static const tealDark = Color(0xFF4FB8A4);
  static const tealDarkContainer = Color(0xFF14453B);

  // Semantic pill colors (always paired with a text label).
  static const urgentBg = Color(0xFFFDECEA);
  static const urgentFg = Color(0xFFB3261E);
  static const warnBg = Color(0xFFFFF3D6);
  static const warnFg = Color(0xFF8A5A00);
  static const okBg = Color(0xFFE6F4EA);
  static const okFg = Color(0xFF137333);
  static const neutralBg = Color(0xFFEEF1EF);
  static const neutralFg = Color(0xFF5C6B64);

  static const urgentBgDark = Color(0xFF3A1D1B);
  static const urgentFgDark = Color(0xFFF2B8B5);
  static const warnBgDark = Color(0xFF33270C);
  static const warnFgDark = Color(0xFFF5C86B);
  static const okBgDark = Color(0xFF12301F);
  static const okFgDark = Color(0xFF8FD6A4);
  static const neutralBgDark = Color(0xFF223029);
  static const neutralFgDark = Color(0xFF9DB3AA);
}

/// Deadline urgency bucket for pill coloring.
enum Urgency { urgent, soon, open, neutral }

Urgency urgencyFor(int? daysLeft, {required bool expectedOrRolling}) {
  if (daysLeft == null) return Urgency.neutral;
  if (daysLeft < 0) return Urgency.neutral;
  if (daysLeft <= 7) return Urgency.urgent;
  if (daysLeft <= 30) return Urgency.soon;
  return Urgency.open;
}

({Color bg, Color fg}) pillColors(BuildContext context, Urgency u) {
  final dark = Theme.of(context).brightness == Brightness.dark;
  switch (u) {
    case Urgency.urgent:
      return dark
          ? (bg: Palette.urgentBgDark, fg: Palette.urgentFgDark)
          : (bg: Palette.urgentBg, fg: Palette.urgentFg);
    case Urgency.soon:
      return dark
          ? (bg: Palette.warnBgDark, fg: Palette.warnFgDark)
          : (bg: Palette.warnBg, fg: Palette.warnFg);
    case Urgency.open:
      return dark
          ? (bg: Palette.okBgDark, fg: Palette.okFgDark)
          : (bg: Palette.okBg, fg: Palette.okFg);
    case Urgency.neutral:
      return dark
          ? (bg: Palette.neutralBgDark, fg: Palette.neutralFgDark)
          : (bg: Palette.neutralBg, fg: Palette.neutralFg);
  }
}

TextTheme _textTheme(Color ink, Color secondary) {
  const f = 'Vazirmatn';
  return TextTheme(
    displaySmall: TextStyle(
        fontFamily: f, fontSize: 26, fontWeight: FontWeight.w800, color: ink, height: 1.5),
    titleLarge: TextStyle(
        fontFamily: f, fontSize: 20, fontWeight: FontWeight.w700, color: ink, height: 1.5),
    titleMedium: TextStyle(
        fontFamily: f, fontSize: 16, fontWeight: FontWeight.w700, color: ink, height: 1.6),
    bodyLarge: TextStyle(
        fontFamily: f, fontSize: 15, fontWeight: FontWeight.w400, color: ink, height: 1.7),
    bodyMedium: TextStyle(
        fontFamily: f, fontSize: 14, fontWeight: FontWeight.w400, color: ink, height: 1.7),
    bodySmall: TextStyle(
        fontFamily: f, fontSize: 12.5, fontWeight: FontWeight.w400, color: secondary, height: 1.6),
    labelLarge: TextStyle(
        fontFamily: f, fontSize: 14, fontWeight: FontWeight.w700, color: ink),
    labelMedium: TextStyle(
        fontFamily: f, fontSize: 12.5, fontWeight: FontWeight.w600, color: secondary),
  );
}

ThemeData lightTheme() {
  final scheme = ColorScheme.light(
    primary: Palette.teal,
    onPrimary: Colors.white,
    primaryContainer: Palette.tealTint,
    onPrimaryContainer: Palette.tealPressed,
    secondary: Palette.tealPressed,
    surface: Palette.lightSurface,
    onSurface: Palette.lightInk,
    onSurfaceVariant: Palette.lightSecondary,
    outline: Palette.lightHairline,
    outlineVariant: Palette.lightHairline,
  );
  return _base(scheme, Palette.lightBg, Palette.lightInk, Palette.lightSecondary,
      shadow: true);
}

ThemeData darkTheme() {
  final scheme = ColorScheme.dark(
    primary: Palette.tealDark,
    onPrimary: const Color(0xFF06231F),
    primaryContainer: Palette.tealDarkContainer,
    onPrimaryContainer: Palette.darkInk,
    secondary: Palette.tealDark,
    surface: Palette.darkSurface,
    surfaceContainerLow: Palette.darkSurface,
    surfaceContainer: Palette.darkSurface2,
    surfaceContainerHigh: Palette.darkSurface3,
    surfaceContainerHighest: Palette.darkSurface3,
    onSurface: Palette.darkInk,
    onSurfaceVariant: Palette.darkSecondary,
    outline: Palette.darkHairline,
    outlineVariant: Palette.darkHairline,
  );
  return _base(scheme, Palette.darkBg, Palette.darkInk, Palette.darkSecondary,
      shadow: false);
}

ThemeData _base(ColorScheme scheme, Color bg, Color ink, Color secondary,
    {required bool shadow}) {
  final cardShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(20),
    side: BorderSide(color: scheme.outline),
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: bg,
    fontFamily: 'Vazirmatn',
    textTheme: _textTheme(ink, secondary),
    cardTheme: CardThemeData(
      color: scheme.surface,
      elevation: shadow ? 1 : 0,
      shadowColor: shadow ? const Color(0x140F766E) : Colors.transparent,
      shape: cardShape,
      margin: EdgeInsets.zero,
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: _GentlePageTransitionsBuilder(),
        TargetPlatform.iOS: _GentlePageTransitionsBuilder(),
      },
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: bg,
      foregroundColor: ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(
          fontFamily: 'Vazirmatn',
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: ink),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        textStyle: const TextStyle(
            fontFamily: 'Vazirmatn', fontSize: 15, fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        side: BorderSide(color: scheme.outline),
        textStyle: const TextStyle(
            fontFamily: 'Vazirmatn', fontSize: 15, fontWeight: FontWeight.w600),
      ),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      side: BorderSide(color: scheme.outline),
      labelStyle: TextStyle(
          fontFamily: 'Vazirmatn', fontSize: 13, fontWeight: FontWeight.w600, color: ink),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: scheme.outline),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: scheme.outline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: scheme.primary, width: 1.6),
      ),
      hintStyle: TextStyle(
          fontFamily: 'Vazirmatn', fontSize: 14, color: secondary),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: scheme.surface,
      indicatorColor: scheme.primaryContainer,
      labelTextStyle: WidgetStateProperty.all(const TextStyle(
          fontFamily: 'Vazirmatn', fontSize: 11.5, fontWeight: FontWeight.w600)),
      height: 68,
    ),
    dividerTheme: DividerThemeData(color: scheme.outline, thickness: 1),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? scheme.onPrimary : null),
      trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? scheme.primary : null),
    ),
  );
}

/// Soft, light page transition: short fade with a small rise.
/// Cheap to render (opacity + transform only), 260ms, ease-out.
class _GentlePageTransitionsBuilder extends PageTransitionsBuilder {
  const _GentlePageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.035),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  }
}
