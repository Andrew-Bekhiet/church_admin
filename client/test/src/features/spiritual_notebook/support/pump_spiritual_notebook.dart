import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/theme/spiritual_notebook_colors.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaisel/kaisel.dart';
import 'package:material_ui/material_ui.dart';

import '../../../test_provider_scope.dart';

abstract final class SpiritualNotebookTestApp {
  /// Pumps [child] in an RTL app in the app's locale, whose localizations
  /// load the dates intl writes in `ar_EG`; [theme] replaces the plain theme
  /// of [brightness], for a test that needs the app's own colours.
  static Future<void> pump(
    WidgetTester tester,
    Widget child, {
    Brightness brightness = Brightness.light,
    bool disableAnimations = false,
    ThemeData? theme,
  }) => tester.pumpWidget(
    TestProviderScope(
      child: TranslationProvider(
        child: MaterialApp(
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          supportedLocales: const [Locale('ar', 'EG')],
          locale: const Locale('ar', 'EG'),
          theme: theme ?? _themeOf(brightness),
          builder: (context, appChild) =>
              _inRtl(context, appChild, disableAnimations: disableAnimations),
          home: Scaffold(body: child),
        ),
      ),
    ),
  );

  /// [pump] under the app's router, starting on [initial].
  static Future<KaiselRouter<AppRoute>> pumpRoute(
    WidgetTester tester,
    AppRoute initial, {
    bool disableAnimations = false,
  }) async {
    final config = KaiselRouterConfig<AppRoute>(
      initial: initial,
      builder: (context, route) => route.build(context),
    );
    await tester.pumpWidget(
      TestProviderScope(
        child: TranslationProvider(
          child: MaterialApp.router(
            routerConfig: config,
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            supportedLocales: const [Locale('ar', 'EG')],
            locale: const Locale('ar', 'EG'),
            theme: _themeOf(Brightness.light),
            builder: (context, appChild) =>
                _inRtl(context, appChild, disableAnimations: disableAnimations),
          ),
        ),
      ),
    );

    return config.router;
  }

  static ThemeData _themeOf(Brightness brightness) => ThemeData(
    brightness: brightness,
    extensions: [SpiritualNotebookColors.forBrightness(brightness)],
  );

  static Widget _inRtl(
    BuildContext context,
    Widget? appChild, {
    required bool disableAnimations,
  }) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: disableAnimations),
    child: Directionality(
      textDirection: TextDirection.rtl,
      child: appChild ?? const SizedBox.shrink(),
    ),
  );
}
