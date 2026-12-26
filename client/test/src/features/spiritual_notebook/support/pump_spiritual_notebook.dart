import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaisel/kaisel.dart';
import 'package:material_ui/material_ui.dart';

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
    MaterialApp(
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      supportedLocales: const [Locale('ar', 'EG')],
      locale: const Locale('ar', 'EG'),
      theme:
          theme ??
          ThemeData(
            brightness: brightness,
            extensions: [SpiritualNotebookColors.forBrightness(brightness)],
          ),
      builder: (context, appChild) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(disableAnimations: disableAnimations),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: appChild ?? const SizedBox.shrink(),
        ),
      ),
      home: Scaffold(body: child),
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
      MaterialApp.router(
        routerConfig: config,
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        supportedLocales: const [Locale('ar', 'EG')],
        locale: const Locale('ar', 'EG'),
        theme: ThemeData(
          extensions: [SpiritualNotebookColors.forBrightness(Brightness.light)],
        ),
        builder: (context, appChild) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(disableAnimations: disableAnimations),
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: appChild ?? const SizedBox.shrink(),
          ),
        ),
      ),
    );

    return config.router;
  }
}
