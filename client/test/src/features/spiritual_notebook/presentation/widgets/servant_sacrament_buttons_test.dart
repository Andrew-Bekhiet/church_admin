import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_sacrament_buttons.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_spiritual_notebook.dart';

void main() {
  group('ServantSacramentButtons', () {
    testWidgets('names communion and confession on their buttons', (
      tester,
    ) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        Padding(
          padding: const EdgeInsetsDirectional.all(16),
          child: ServantSacramentButtons(
            onCommunionTap: () {},
            onConfessionTap: () {},
          ),
        ),
      );

      String? labelOf(Key button) => tester
          .widget<Text>(
            find.descendant(
              of: find.byKey(button),
              matching: find.byType(Text),
            ),
          )
          .data;
      expect(labelOf(ServantSacramentButtonsKeys.communionButton), 'التناول');
      expect(labelOf(ServantSacramentButtonsKeys.confessionButton), 'الاعتراف');
    });

    testWidgets('confession is not offered without its callback', (
      tester,
    ) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        Padding(
          padding: const EdgeInsetsDirectional.all(16),
          child: ServantSacramentButtons(onCommunionTap: () {}),
        ),
      );

      expect(
        find.byKey(ServantSacramentButtonsKeys.communionButton),
        findsOneWidget,
      );
      expect(
        find.byKey(ServantSacramentButtonsKeys.confessionButton),
        findsNothing,
      );
    });

    testWidgets('tapping each button invokes its own callback', (tester) async {
      bool communionTapped = false;
      bool confessionTapped = false;

      await SpiritualNotebookTestApp.pump(
        tester,
        Padding(
          padding: const EdgeInsetsDirectional.all(16),
          child: ServantSacramentButtons(
            onCommunionTap: () => communionTapped = true,
            onConfessionTap: () => confessionTapped = true,
          ),
        ),
      );

      await tester.tap(find.byKey(ServantSacramentButtonsKeys.communionButton));
      await tester.tap(
        find.byKey(ServantSacramentButtonsKeys.confessionButton),
      );
      await tester.pump();

      expect(communionTapped, isTrue);
      expect(confessionTapped, isTrue);
    });

    testWidgets('both buttons meet 48dp minimum touch target size', (
      tester,
    ) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        Padding(
          padding: const EdgeInsetsDirectional.all(16),
          child: ServantSacramentButtons(
            onCommunionTap: () {},
            onConfessionTap: () {},
          ),
        ),
      );

      final communionSize = tester.getSize(
        find.byKey(ServantSacramentButtonsKeys.communionButton),
      );
      final confessionSize = tester.getSize(
        find.byKey(ServantSacramentButtonsKeys.confessionButton),
      );

      expect(communionSize.width, greaterThanOrEqualTo(48));
      expect(communionSize.height, greaterThanOrEqualTo(48));
      expect(confessionSize.width, greaterThanOrEqualTo(48));
      expect(confessionSize.height, greaterThanOrEqualTo(48));
    });
  });
}
