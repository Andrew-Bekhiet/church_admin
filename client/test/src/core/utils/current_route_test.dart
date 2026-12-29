import 'package:church_admin/src/core/utils/current_route.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../material_ui_test_app.dart';

void main() {
  group('BuildContext.isCurrentRoute', () {
    const screen = ValueKey(#screen);

    Future<BuildContext> pumpScreen(WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialUiTestApp.withThemeAndLocale(
          child: const Scaffold(key: screen),
        ),
      );
      await tester.pumpAndSettle();

      return tester.element(find.byKey(screen));
    }

    testWidgets('is true on the route on top', (tester) async {
      final context = await pumpScreen(tester);

      expect(context.isCurrentRoute, isTrue);
    });

    testWidgets('is false under a dialog', (tester) async {
      final context = await pumpScreen(tester);

      showDialog<void>(context: context, builder: (_) => const AlertDialog());
      await tester.pumpAndSettle();

      expect(context.isCurrentRoute, isFalse);
    });

    testWidgets('is false once the screen is gone', (tester) async {
      final context = await pumpScreen(tester);

      await tester.pumpWidget(const SizedBox.shrink());

      expect(context.isCurrentRoute, isFalse);
    });
  });
}
