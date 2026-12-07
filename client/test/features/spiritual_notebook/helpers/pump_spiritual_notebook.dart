import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> pumpSpiritualNotebookApp(
  WidgetTester tester,
  Widget child, {
  Brightness brightness = Brightness.light,
  bool disableAnimations = false,
}) => tester.pumpWidget(
  MaterialApp(
    theme: ThemeData(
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
