import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  static const String serif = 'Lora';

  static const TextStyle serifStyle = TextStyle(
    fontFamily: serif,
    fontVariations: <FontVariation>[FontVariation('wght', 500)],
  );

  static const TextStyle serifBold = TextStyle(
    fontFamily: serif,
    fontVariations: <FontVariation>[FontVariation('wght', 650)],
  );

  static ThemeData get light => _build(
    ColorScheme.fromSeed(seedColor: AppColors.sage).copyWith(
      primary: AppColors.sage,
      tertiary: AppColors.terracotta,
      surface: AppColors.cream,
      onSurface: AppColors.ink,
      surfaceContainerLowest: Colors.white,
      surfaceContainerLow: AppColors.paper,
      surfaceContainer: const Color(0xFFF2EBDD),
      surfaceContainerHigh: AppColors.beige,
      surfaceContainerHighest: const Color(0xFFE2D6C0),
      outlineVariant: const Color(0xFFDCD2BF),
    ),
  );

  static ThemeData get dark => _build(
    ColorScheme.fromSeed(
      seedColor: AppColors.sage,
      brightness: Brightness.dark,
    ).copyWith(
      primary: AppColors.sageLight,
      tertiary: const Color(0xFFE0A07E),
      surface: AppColors.night,
      surfaceContainerLowest: const Color(0xFF151411),
      surfaceContainerLow: AppColors.nightCard,
      surfaceContainer: const Color(0xFF2B2924),
      surfaceContainerHigh: AppColors.nightBeige,
      surfaceContainerHighest: const Color(0xFF3B362E),
      outlineVariant: const Color(0xFF433E35),
    ),
  );

  static ThemeData _build(ColorScheme colors) {
    final ThemeData base = ThemeData(useMaterial3: true, colorScheme: colors);
    final TextTheme text = base.textTheme;

    return base.copyWith(
      scaffoldBackgroundColor: colors.surface,
      textTheme: text.copyWith(
        displaySmall: text.displaySmall?.merge(serifStyle),
        headlineMedium: text.headlineMedium?.merge(serifStyle),
        headlineSmall: text.headlineSmall?.merge(serifStyle),
        titleLarge: text.titleLarge?.merge(serifStyle),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: serifBold.copyWith(
          fontSize: 22,
          color: colors.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: colors.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: colors.outlineVariant.withValues(alpha: 0.6)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colors.surfaceContainerLow,
        indicatorColor: colors.primary.withValues(alpha: 0.16),
        surfaceTintColor: Colors.transparent,
        height: 66,
        labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surfaceContainerLow,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colors.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colors.outlineVariant),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: const StadiumBorder(),
        side: BorderSide(color: colors.outlineVariant),
        backgroundColor: colors.surfaceContainerLow,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
    );
  }
}
