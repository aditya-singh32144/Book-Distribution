import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Motion and layout constants for a calm, hand-bound book feel.
abstract final class AppDesign {
  static const double cardRadius = 18.0;
  static const double buttonRadius = 14.0;
  static const double buttonHeight = 52.0;
  static const double borderWidth = 1.2;
  static const double minTouchTarget = 48.0;
  static const Duration gentleMotion = Duration(milliseconds: 250);
  static const Curve gentleCurve = Curves.easeOutCubic;
}

/// Builds the single light-only [ThemeData] for the application.
ThemeData buildAppLightTheme() {
  final baseTextTheme = GoogleFonts.muktaTextTheme();
  final headingStyle = GoogleFonts.tiroDevanagariHindi(
    color: AppColors.woodBrownText,
    fontWeight: FontWeight.w400,
  );

  final textTheme = baseTextTheme.copyWith(
    displayLarge: headingStyle.copyWith(fontSize: 34, height: 1.25),
    displayMedium: headingStyle.copyWith(fontSize: 28, height: 1.25),
    displaySmall: headingStyle.copyWith(fontSize: 24, height: 1.3),
    headlineLarge: headingStyle.copyWith(fontSize: 24, height: 1.3),
    headlineMedium: headingStyle.copyWith(fontSize: 21, height: 1.3),
    headlineSmall: headingStyle.copyWith(fontSize: 19, height: 1.35),
    titleLarge: headingStyle.copyWith(fontSize: 20, height: 1.35),
    titleMedium: GoogleFonts.mukta(
      fontSize: 17,
      fontWeight: FontWeight.w600,
      color: AppColors.woodBrownText,
      height: 1.35,
    ),
    titleSmall: GoogleFonts.mukta(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      color: AppColors.secondaryText,
      height: 1.35,
    ),
    bodyLarge: GoogleFonts.mukta(
      fontSize: 18,
      fontWeight: FontWeight.w400,
      color: AppColors.woodBrownText,
      height: 1.45,
    ),
    bodyMedium: GoogleFonts.mukta(
      fontSize: 16,
      fontWeight: FontWeight.w400,
      color: AppColors.woodBrownText,
      height: 1.45,
    ),
    bodySmall: GoogleFonts.mukta(
      fontSize: 15,
      fontWeight: FontWeight.w400,
      color: AppColors.secondaryText,
      height: 1.4,
    ),
    labelLarge: GoogleFonts.mukta(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      color: AppColors.woodBrownText,
      height: 1.25,
    ),
    labelMedium: GoogleFonts.mukta(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      color: AppColors.secondaryText,
      height: 1.25,
    ),
  );

  const colorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.saffronBrown,
    onPrimary: AppColors.parchmentCard,
    primaryContainer: AppColors.blush,
    onPrimaryContainer: AppColors.woodBrownText,
    secondary: AppColors.roseAccent,
    onSecondary: AppColors.parchmentCard,
    secondaryContainer: AppColors.blush,
    onSecondaryContainer: AppColors.woodBrownText,
    tertiary: AppColors.tulsiGreen,
    onTertiary: AppColors.parchmentCard,
    error: AppColors.error,
    onError: AppColors.parchmentCard,
    surface: AppColors.parchmentCard,
    onSurface: AppColors.woodBrownText,
    onSurfaceVariant: AppColors.secondaryText,
    outline: AppColors.brassBorder,
    outlineVariant: AppColors.brassBorder,
    shadow: AppColors.warmShadow,
  );

  final cardShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(AppDesign.cardRadius),
    side: const BorderSide(
      color: AppColors.brassBorder,
      width: AppDesign.borderWidth,
    ),
  );

  final buttonShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(AppDesign.buttonRadius),
  );

  final buttonTextStyle = GoogleFonts.mukta(
    fontSize: 16,
    fontWeight: FontWeight.w600,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: AppColors.creamBackground,
    textTheme: textTheme,
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.creamBackground,
      foregroundColor: AppColors.woodBrownText,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: headingStyle.copyWith(fontSize: 22),
      iconTheme: const IconThemeData(
        color: AppColors.woodBrownText,
        size: 24,
      ),
    ),
    cardTheme: CardThemeData(
      color: AppColors.parchmentCard,
      elevation: 2,
      shadowColor: AppColors.warmShadow,
      shape: cardShape,
      margin: EdgeInsets.zero,
    ),
    dividerTheme: const DividerThemeData(
      color: AppColors.brassBorder,
      thickness: 1,
      space: 24,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.saffronBrown,
        foregroundColor: AppColors.parchmentCard,
        minimumSize: const Size(AppDesign.minTouchTarget, AppDesign.buttonHeight),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: buttonShape,
        elevation: 1,
        shadowColor: AppColors.warmShadow,
        textStyle: buttonTextStyle,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.saffronBrown,
        foregroundColor: AppColors.parchmentCard,
        minimumSize: const Size(AppDesign.minTouchTarget, AppDesign.buttonHeight),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: buttonShape,
        textStyle: buttonTextStyle,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.saffronBrown,
        backgroundColor: AppColors.parchmentCard,
        minimumSize: const Size(AppDesign.minTouchTarget, AppDesign.buttonHeight),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        side: const BorderSide(
          color: AppColors.brassBorder,
          width: AppDesign.borderWidth,
        ),
        shape: buttonShape,
        textStyle: buttonTextStyle,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.saffronBrown,
        minimumSize: const Size(AppDesign.minTouchTarget, AppDesign.minTouchTarget),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        shape: buttonShape,
        textStyle: buttonTextStyle,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.parchmentCard,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      labelStyle: GoogleFonts.mukta(
        fontSize: 16,
        color: AppColors.secondaryText,
      ),
      hintStyle: GoogleFonts.mukta(
        fontSize: 16,
        color: AppColors.secondaryText,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppDesign.buttonRadius),
        borderSide: const BorderSide(
          color: AppColors.brassBorder,
          width: AppDesign.borderWidth,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppDesign.buttonRadius),
        borderSide: const BorderSide(
          color: AppColors.brassBorder,
          width: AppDesign.borderWidth,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppDesign.buttonRadius),
        borderSide: const BorderSide(
          color: AppColors.saffronBrown,
          width: 1.8,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppDesign.buttonRadius),
        borderSide: const BorderSide(
          color: AppColors.error,
          width: AppDesign.borderWidth,
        ),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: AppColors.parchmentCard,
      selectedColor: AppColors.blush,
      disabledColor: AppColors.creamBackground,
      secondarySelectedColor: AppColors.blush,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      labelStyle: GoogleFonts.mukta(
        fontSize: 15,
        fontWeight: FontWeight.w500,
        color: AppColors.woodBrownText,
      ),
      secondaryLabelStyle: GoogleFonts.mukta(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: AppColors.woodBrownText,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDesign.buttonRadius),
        side: const BorderSide(
          color: AppColors.brassBorder,
          width: AppDesign.borderWidth,
        ),
      ),
    ),
    tabBarTheme: TabBarThemeData(
      labelColor: AppColors.saffronBrown,
      unselectedLabelColor: AppColors.secondaryText,
      indicatorColor: AppColors.saffronBrown,
      indicatorSize: TabBarIndicatorSize.label,
      dividerColor: AppColors.brassBorder.withValues(alpha: 0.45),
      labelStyle: GoogleFonts.mukta(
        fontSize: 16,
        fontWeight: FontWeight.w600,
      ),
      unselectedLabelStyle: GoogleFonts.mukta(
        fontSize: 16,
        fontWeight: FontWeight.w400,
      ),
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: AppColors.parchmentCard,
      selectedItemColor: AppColors.saffronBrown,
      unselectedItemColor: AppColors.secondaryText,
      selectedLabelStyle: GoogleFonts.mukta(
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
      unselectedLabelStyle: GoogleFonts.mukta(
        fontSize: 13,
        fontWeight: FontWeight.w400,
      ),
      type: BottomNavigationBarType.fixed,
      elevation: 4,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.parchmentCard,
      indicatorColor: AppColors.blush.withValues(alpha: 0.65),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return GoogleFonts.mukta(
          fontSize: 13,
          fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          color: selected ? AppColors.saffronBrown : AppColors.secondaryText,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(
          color: selected ? AppColors.saffronBrown : AppColors.secondaryText,
          size: 24,
        );
      }),
    ),
    listTileTheme: const ListTileThemeData(
      minTileHeight: AppDesign.minTouchTarget,
      iconColor: AppColors.saffronBrown,
      textColor: AppColors.woodBrownText,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        return states.contains(WidgetState.selected)
            ? AppColors.saffronBrown
            : AppColors.secondaryText;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        return states.contains(WidgetState.selected)
            ? AppColors.blush
            : AppColors.creamBackground;
      }),
      trackOutlineColor: const WidgetStatePropertyAll(AppColors.brassBorder),
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith((states) {
        return states.contains(WidgetState.selected)
            ? AppColors.saffronBrown
            : Colors.transparent;
      }),
      checkColor: const WidgetStatePropertyAll(AppColors.parchmentCard),
      side: const BorderSide(color: AppColors.brassBorder, width: 1.5),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.saffronBrown,
      linearTrackColor: AppColors.creamBackground,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.parchmentCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDesign.cardRadius),
        side: const BorderSide(
          color: AppColors.brassBorder,
          width: AppDesign.borderWidth,
        ),
      ),
    ),
    datePickerTheme: DatePickerThemeData(
      backgroundColor: AppColors.parchmentCard,
      headerBackgroundColor: AppColors.saffronBrown,
      headerForegroundColor: AppColors.parchmentCard,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDesign.cardRadius),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.woodBrownText,
      contentTextStyle: GoogleFonts.mukta(
        fontSize: 16,
        color: AppColors.parchmentCard,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDesign.buttonRadius),
      ),
      behavior: SnackBarBehavior.floating,
    ),
  );
}
