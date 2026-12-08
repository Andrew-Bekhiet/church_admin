import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

abstract final class SpiritualNotebookTestApp {
  /// Pumps [child] in an RTL app; [theme] replaces the plain theme of
  /// [brightness], for a test that needs the app's own colours.
  static Future<void> pump(
    WidgetTester tester,
    Widget child, {
    Brightness brightness = Brightness.light,
    bool disableAnimations = false,
    ThemeData? theme,
  }) => tester.pumpWidget(
    MaterialApp(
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
}
