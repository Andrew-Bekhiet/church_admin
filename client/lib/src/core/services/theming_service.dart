import 'dart:async';

import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/services/app_typography.dart';
import 'package:church_admin/src/core/utils/liturgy_season.dart';
import 'package:church_admin/src/features/data_checks/presentation/data_check_colors.dart';
import 'package:church_admin/src/features/settings/application/user_preferences_service.dart';
import 'package:church_admin/src/features/settings/domain/theme_choice.dart';
import 'package:church_admin/src/features/settings/domain/theme_preferences.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/theme/spiritual_notebook_colors.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:derived_colors/derived_colors.dart';
import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:flutter/foundation.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rxdart/rxdart.dart';
import 'package:tinycolor2/tinycolor2.dart';

class ThemingService with WidgetsBindingObserver {
  static ThemingService get I =>
      globalProviderContainer.read(themingServiceProvider);

  static const int _feastTertiaryDesaturation = 90;
  static const int _seededColorCount = 7;
  static const double _cornerRadius = 10;
  static const double _chipIconSize = 22;
  static const double _chipRadius = 5;
  static const double _dividerInset = 16;
  static const double _dividerOpacity = 0.54;

  static ThemeData getDefault({
    bool? isDarkOverride,
    bool? greatFeastThemeOverride,
    UserPreferencesService? userPreferencesService,
  }) {
    late final effectiveUserPreferencesService =
        userPreferencesService ?? UserPreferencesService.I;

    bool isDark =
        isDarkOverride ??
        effectiveUserPreferencesService.themeChoice.isDarkUnder(
          PlatformDispatcher.instance.platformBrightness,
        );

    final bool greatFeastTheme =
        greatFeastThemeOverride ??
        effectiveUserPreferencesService.greatFeastTheme;

    Color? greatFeastSeed;

    bool isUsingGreatFeastTheme = false;

    if (greatFeastTheme) {
      switch (LiturgySeason.current) {
        case LiturgySeason.holyWeek:
          greatFeastSeed = Colors.black;
          isDark = true;
          isUsingGreatFeastTheme = true;

        case LiturgySeason.pentecost:
          greatFeastSeed = Colors.white;
          isDark = false;
          isUsingGreatFeastTheme = true;

        case _:
      }
    }

    final bool isLight = !isDark;

    final flexThemeDataFactory = isDark
        ? FlexThemeData.dark
        : FlexThemeData.light;

    final flexSchemeColor = greatFeastSeed != null
        ? FlexSchemeColor.from(
            primary: greatFeastSeed,
            tertiary: greatFeastSeed.desaturate(_feastTertiaryDesaturation),
          )
        : FlexSchemeColor.from(
            primary: AppColors.primary,
            secondary: AppColors.secondary,
            tertiary: AppColors.tertiary,
          );

    final rawThemeData = flexThemeDataFactory(
      colors: isLight ? flexSchemeColor : flexSchemeColor.toDark(),
      usedColors: _seededColorCount,
      surfaceMode: isLight ? FlexSurfaceMode.level : null,
      blendLevel: isLight ? 1 : 0,
      surfaceTint: isLight ? const Color(0xFF98651E) : null,
      subThemesData: FlexSubThemesData(
        interactionEffects: true,
        tintedDisabledControls: true,
        scaffoldBackgroundBaseColor: FlexScaffoldBaseColor.surfaceContainer,
        scaffoldBackgroundSchemeColor: isLight
            ? SchemeColor.tertiaryFixed
            : SchemeColor.onTertiary,
        useM2StyleDividerInM3: true,
        defaultRadius: _cornerRadius,
        switchThumbSchemeColor: SchemeColor.secondaryContainer,
        inputDecoratorBorderType: FlexInputBorderType.outline,
        inputDecoratorUnfocusedBorderIsColored: true,
        inputDecoratorPrefixIconSchemeColor: isLight
            ? SchemeColor.primary
            : null,
        inputDecoratorSuffixIconSchemeColor: isLight
            ? SchemeColor.primary
            : null,
        fabUseShape: true,
        fabAlwaysCircular: true,
        fabForegroundSchemeColor: isUsingGreatFeastTheme
            ? SchemeColor.onPrimaryContainer
            : SchemeColor.onPrimary,
        chipSchemeColor: SchemeColor.transparent,
        chipSelectedSchemeColor: SchemeColor.primary,
        chipSecondarySelectedSchemeColor: SchemeColor.primary,
        chipIconSize: _chipIconSize,
        chipRadius: _chipRadius,
        alignedDropdown: true,
        dialogBackgroundSchemeColor: isLight
            ? SchemeColor.secondaryContainer
            : null,
        appBarBackgroundSchemeColor: isLight ? SchemeColor.tertiary : null,
        useInputDecoratorThemeInDialogs: true,
        bottomNavigationBarSelectedLabelSchemeColor: SchemeColor.onPrimary,
        bottomNavigationBarMutedUnselectedLabel: true,
        bottomNavigationBarSelectedIconSchemeColor: SchemeColor.onPrimary,
        bottomNavigationBarMutedUnselectedIcon: true,
        bottomNavigationBarBackgroundSchemeColor: SchemeColor.primary,
        bottomNavigationBarShowUnselectedLabels: false,
        menuRadius: _cornerRadius,
        navigationRailUseIndicator: true,
        navigationRailLabelType: NavigationRailLabelType.all,
      ),
      keyColors: FlexKeyColors(
        useSecondary: true,
        useTertiary: true,
        useError: true,
        keepPrimary: isLight,
        keepSecondary: isLight,
        keepTertiary: isLight,
        useExpressiveOnContainerColors: false,
      ),
      variant: FlexSchemeVariant.fidelity,
      visualDensity: FlexColorScheme.comfortablePlatformDensity,
      cupertinoOverrideTheme: const CupertinoThemeData(applyThemeToAll: true),
      textTheme: AppTypography.defaultRoles,
    );

    final colorScheme = rawThemeData.colorScheme;

    final Typography typography = AppTypography.build(
      platform: defaultTargetPlatform,
      colorScheme: colorScheme,
    );

    final ThemeData themeData = ThemeData.localize(
      rawThemeData.copyWith(
        textTheme: isLight ? typography.black : typography.white,
        typography: typography,
      ),
      typography.geometryThemeFor(ScriptCategory.tall),
    );

    final scaffoldBackgroundColor = themeData.scaffoldBackgroundColor;
    final chipLabelColor = WidgetStateColor.resolveWith(
      (states) => states.contains(WidgetState.selected)
          ? themeData.colorScheme.onPrimary
          : themeData.textTheme.titleMedium?.color ??
                themeData.colorScheme.onSurface,
    );

    return themeData.copyWith(
      filledButtonTheme: FilledButtonThemeData(
        style: themeData.filledButtonTheme.style?.copyWith(
          textStyle: WidgetStateProperty.all(themeData.textTheme.titleMedium),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: themeData.elevatedButtonTheme.style?.copyWith(
          foregroundColor: isUsingGreatFeastTheme
              ? WidgetStateProperty.all(colorScheme.onSecondaryContainer)
              : null,
          iconColor: WidgetStateProperty.all(colorScheme.onSecondaryContainer),
          textStyle: WidgetStateProperty.all(themeData.textTheme.titleMedium),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: themeData.outlinedButtonTheme.style?.copyWith(
          foregroundColor: isUsingGreatFeastTheme
              ? WidgetStateProperty.all(colorScheme.onPrimary)
              : null,
          textStyle: WidgetStateProperty.all(themeData.textTheme.titleMedium),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: themeData.textButtonTheme.style?.copyWith(
          foregroundColor: isUsingGreatFeastTheme && isLight
              ? WidgetStateProperty.all(colorScheme.onPrimary)
              : null,
          textStyle: WidgetStateProperty.all(themeData.textTheme.titleMedium),
        ),
      ),
      appBarTheme: themeData.appBarTheme.copyWith(
        backgroundColor: scaffoldBackgroundColor,
        elevation: 0,
        foregroundColor: scaffoldBackgroundColor.findInvert(),
      ),
      cardTheme: themeData.cardTheme.copyWith(
        color: colorScheme.primaryContainer,
        clipBehavior: Clip.antiAlias,
      ),
      inputDecorationTheme: isUsingGreatFeastTheme
          ? null
          : themeData.inputDecorationTheme.copyWith(
              suffixIconColor: colorScheme.primaryContainer,
              prefixIconColor: colorScheme.primaryContainer,
            ),
      dividerTheme: themeData.dividerTheme.copyWith(
        thickness: 1,
        space: 0,
        indent: _dividerInset,
        endIndent: _dividerInset,
        color: colorScheme.secondary.withValues(alpha: _dividerOpacity),
      ),
      // colorScheme.onPrimary is white, computed under the assumption that
      // primary is a dark saturated tone; this app's primary is a light
      // gold/tan brand color, so white content on it is washed out.
      // onPrimaryContainer stays properly dark against that same color.
      chipTheme: themeData.chipTheme.copyWith(
        color: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? themeData.colorScheme.primary
              : themeData.scaffoldBackgroundColor,
        ),
        checkmarkColor: colorScheme.onPrimary,
        labelStyle: themeData.textTheme.titleMedium?.copyWith(
          color: chipLabelColor,
        ),
        secondaryLabelStyle: themeData.textTheme.titleMedium?.copyWith(
          color: chipLabelColor,
        ),
      ),
      visualDensity: VisualDensity.adaptivePlatformDensity,
      extensions: _themeExtensions(colorScheme),
      actionIconTheme: ActionIconThemeData(
        drawerButtonIconBuilder: (_) => const Icon(Symbols.menu),
        endDrawerButtonIconBuilder: (_) => const Icon(Symbols.menu),
        closeButtonIconBuilder: (_) => const Icon(Symbols.close),
        backButtonIconBuilder: (_) => const Icon(Symbols.arrow_back_ios_new),
      ),
    );
  }

  static List<ThemeExtension<dynamic>> _themeExtensions(
    ColorScheme colorScheme,
  ) => [
    DataCheckColors.forScheme(colorScheme),
    SpiritualNotebookColors.from(colorScheme),
  ];

  final UserPreferencesService _userPreferencesService;

  final BehaviorSubject<ThemeData> _themeData;

  late final StreamSubscription<ThemePreferences> _themePreferencesSubscription;

  Stream<ThemeData> get stream => _themeData.share();

  ThemeData get theme => _themeData.value;
  set theme(ThemeData themeData) {
    _themeData.add(themeData);
  }

  factory ThemingService({
    required UserPreferencesService userPreferencesService,
  }) => ThemingService.withInitialThemeata(
    userPreferencesService: userPreferencesService,
    initialTheme: getDefault(userPreferencesService: userPreferencesService),
  );

  ThemingService.withInitialThemeata({
    required this._userPreferencesService,
    required ThemeData initialTheme,
  }) : _themeData = BehaviorSubject.seeded(initialTheme) {
    WidgetsBinding.instance.addObserver(this);
    _themePreferencesSubscription = _userPreferencesService
        .themePreferencesStream
        .listen(
          (_) => theme = getDefault(
            userPreferencesService: _userPreferencesService,
          ),
        );
  }

  @override
  void didChangePlatformBrightness() {
    switchTheme(_userPreferencesService.themeChoice);
  }

  void switchTheme(ThemeChoice themeChoice) {
    theme = getDefault(
      isDarkOverride: themeChoice.isDarkUnder(
        PlatformDispatcher.instance.platformBrightness,
      ),
    );
  }

  Future<void> dispose() async {
    await _themePreferencesSubscription.cancel();
    await _themeData.close();
  }
}

abstract final class AppColors {
  static const Color primary = Color(0xFFB38A58);
  static const Color secondary = Color(0xFFC7A483);
  static const Color tertiary = Color(0xFFE2CABF);
}

extension ChurchAdminTheming on ThemeData {
  /// Workaround for flutter issue [#118063](https://github.com/flutter/flutter/issues/118063)
  ButtonStyle? get filledTonalButtonStyleWorkaround =>
      brightness == Brightness.light
      ? filledButtonTheme.style?.copyWith(
          backgroundColor: WidgetStateProperty.all(colorScheme.primaryFixed),
        )
      : filledButtonTheme.style;

  ButtonStyle? get largeFilledButtonStyle => filledButtonTheme.style?.copyWith(
    textStyle: WidgetStateProperty.all(textTheme.titleLarge),
  );

  ButtonStyle get primaryContainerFilledButtonStyle => FilledButton.styleFrom(
    backgroundColor: colorScheme.primaryContainer,
    foregroundColor: colorScheme.onPrimaryContainer,
  );
}
