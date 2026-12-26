import 'package:material_ui/material_ui.dart';
import '../shared/components.dart';

const teal = Color(0xff00695d);
const paper = Color(0xfffffaf3);

ThemeData vocoTheme() {
  final colors = ColorScheme.fromSeed(seedColor: teal).copyWith(
    primary: teal,
    onPrimary: Colors.white,
    surface: paper,
    tertiaryContainer: butter,
    onTertiaryContainer: ink,
    onSurface: ink,
    secondaryContainer: mint,
    onSecondaryContainer: ink,
    outlineVariant: const Color(0xffdedfd6),
  );
  final base = ThemeData(colorScheme: colors);
  return base.copyWith(
    scaffoldBackgroundColor: paper,
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: paper,
      showDragHandle: true,
    ),
    dividerColor: colors.outlineVariant,
    appBarTheme: const AppBarThemeData(
      backgroundColor: paper,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(
        fontSize: 21,
        fontWeight: FontWeight.w800,
        color: ink,
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: colors.outlineVariant),
        borderRadius: BorderRadius.circular(20),
      ),
    ),
    chipTheme: base.chipTheme.copyWith(
      selectedColor: mint,
      side: BorderSide(color: colors.outlineVariant),
    ),
    navigationBarTheme: NavigationBarThemeData(
      labelTextStyle: WidgetStatePropertyAll(
        base.textTheme.labelMedium!.copyWith(
          fontWeight: FontWeight.w700,
          color: ink,
        ),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: ink,
    ),
    textTheme: base.textTheme.copyWith(
      headlineSmall: base.textTheme.headlineSmall!.copyWith(
        fontWeight: FontWeight.w900,
        letterSpacing: -.6,
        color: ink,
      ),
      headlineLarge: base.textTheme.headlineLarge!.copyWith(
        fontWeight: FontWeight.w900,
        letterSpacing: -1,
        color: ink,
      ),
      titleMedium: base.textTheme.titleMedium!.copyWith(
        fontWeight: FontWeight.w700,
        color: ink,
      ),
      bodyMedium: base.textTheme.bodyMedium!.copyWith(
        fontSize: 16,
        height: 1.42,
        color: ink,
      ),
      titleLarge: base.textTheme.titleLarge!.copyWith(
        fontSize: 22,
        fontWeight: FontWeight.w800,
        color: ink,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 54),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        textStyle: base.textTheme.labelLarge!.copyWith(
          fontWeight: FontWeight.w700,
          fontSize: 17,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 50),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17)),
      ),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
    ),
  );
}

ThemeData vocoDarkTheme() {
  final colors =
      ColorScheme.fromSeed(
        seedColor: teal,
        brightness: Brightness.dark,
      ).copyWith(
        primary: const Color(0xff8df2cc),
        onPrimary: ink,
        surface: const Color(0xff09251f),
        onSurface: const Color(0xfff2fff9),
        secondaryContainer: const Color(0xff174c41),
        onSecondaryContainer: Colors.white,
        outlineVariant: const Color(0xff4a7068),
      );
  final base = ThemeData(colorScheme: colors);
  final light = vocoTheme();
  return base.copyWith(
    scaffoldBackgroundColor: colors.surface,
    appBarTheme: base.appBarTheme.copyWith(
      backgroundColor: colors.surface,
      scrolledUnderElevation: 0,
    ),
    filledButtonTheme: light.filledButtonTheme,
    outlinedButtonTheme: light.outlinedButtonTheme,
    inputDecorationTheme: light.inputDecorationTheme.copyWith(
      fillColor: colors.surfaceContainerHigh,
    ),
    textTheme: light.textTheme.apply(
      bodyColor: colors.onSurface,
      displayColor: colors.onSurface,
    ),
    cardTheme: light.cardTheme.copyWith(color: colors.surfaceContainer),
    chipTheme: base.chipTheme.copyWith(
      selectedColor: colors.secondaryContainer,
    ),
  );
}

ThemeData contrastTheme(ThemeData theme) {
  final dark = theme.brightness == Brightness.dark;
  final foreground = dark ? Colors.white : Colors.black;
  final colors = theme.colorScheme.copyWith(
    onSurface: foreground,
    onSurfaceVariant: foreground,
    outlineVariant: foreground,
    outline: foreground,
    primary: dark ? const Color(0xffb6ffde) : const Color(0xff003e35),
  );
  return theme.copyWith(
    colorScheme: colors,
    textTheme: theme.textTheme.apply(
      bodyColor: foreground,
      displayColor: foreground,
    ),
    cardTheme: theme.cardTheme.copyWith(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: foreground, width: 1.5),
      ),
    ),
  );
}
