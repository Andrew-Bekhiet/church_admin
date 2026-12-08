import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_spiritual_notebook.dart';

void main() {
  group('ServantSacramentButtons', () {
    testWidgets(
      'renders communion and confession buttons without last-date subtitles when unknown',
      (tester) async {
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

        final communionFinder = find.byKey(
          ServantSacramentButtonsKeys.communionButton,
        );
        final confessionFinder = find.byKey(
          ServantSacramentButtonsKeys.confessionButton,
        );

        expect(communionFinder, findsOneWidget);
        expect(confessionFinder, findsOneWidget);
        expect(
          tester
              .widget<Text>(
                find.descendant(
                  of: communionFinder,
                  matching: find.byType(Text),
                ),
              )
              .data,
          'التناول',
        );
        expect(
          tester
              .widget<Text>(
                find.descendant(
                  of: confessionFinder,
                  matching: find.byType(Text),
                ),
              )
              .data,
          'الاعتراف',
        );
        expect(
          find.byKey(ServantSacramentButtonsKeys.communionLastDate),
          findsNothing,
        );
        expect(
          find.byKey(ServantSacramentButtonsKeys.confessionLastDate),
          findsNothing,
        );
      },
    );

    testWidgets('shows formatted last date under each button when provided', (
      tester,
    ) async {
      const communionDate = '١٥ نوفمبر';
      const confessionDate = '٣ نوفمبر';

      await SpiritualNotebookTestApp.pump(
        tester,
        Padding(
          padding: const EdgeInsetsDirectional.all(16),
          child: ServantSacramentButtons(
            onCommunionTap: () {},
            onConfessionTap: () {},
            lastCommunionDate: communionDate,
            lastConfessionDate: confessionDate,
          ),
        ),
      );

      expect(
        tester
            .widget<Text>(
              find.byKey(ServantSacramentButtonsKeys.communionLastDate),
            )
            .data,
        'آخر مرة: $communionDate',
      );
      expect(
        tester
            .widget<Text>(
              find.byKey(ServantSacramentButtonsKeys.confessionLastDate),
            )
            .data,
        'آخر مرة: $confessionDate',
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
            lastCommunionDate: 'الأحد الماضي',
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
