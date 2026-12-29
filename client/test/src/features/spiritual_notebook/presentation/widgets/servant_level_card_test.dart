import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_level_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../contrast_ratio.dart';
import '../../support/notebook_contrast.dart';
import '../../support/pump_spiritual_notebook.dart';

void main() {
  const longName = 'مستوى الثبات في المحبة والصلاة كل يوم مع الكنيسة';

  String? textOf(WidgetTester tester, Key key) =>
      tester.widget<Text>(find.byKey(key)).data;

  group('ServantLevelCard', () {
    testWidgets("reads the level's name and the part", (tester) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        const ServantLevelCard(level: 3, part: 2, levelName: 'الثبات'),
      );

      expect(
        textOf(tester, ServantLevelCardKeys.value),
        'الثبات، الجزء ٢',
      );
    });

    testWidgets('without a name reads the level by its number', (tester) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        const ServantLevelCard(level: 3, part: 2),
      );

      expect(
        textOf(tester, ServantLevelCardKeys.value),
        'المستوى ٣، الجزء ٢',
      );
    });

    testWidgets('a servant who may not set his rule cannot edit his level', (
      tester,
    ) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        const ServantLevelCard(level: 3, part: 2),
      );

      expect(find.byKey(ServantLevelCardKeys.edit), findsNothing);
    });

    testWidgets('says that the level is being saved', (tester) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        ServantLevelCard(level: 3, part: 2, isSaving: true, onEdit: () {}),
      );

      expect(find.byKey(ServantLevelCardKeys.saving), findsOneWidget);
    });

    testWidgets('«تعديل» does nothing while it is off', (tester) async {
      int edits = 0;

      await SpiritualNotebookTestApp.pump(
        tester,
        ServantLevelCard(
          level: 3,
          part: 2,
          isEditEnabled: false,
          onEdit: () => edits++,
        ),
      );
      await tester.tap(find.byKey(ServantLevelCardKeys.edit));

      expect(edits, 0);
    });

    testWidgets('shows no level while none is known', (tester) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        const ServantLevelCard(level: null, part: null),
      );

      expect(find.byKey(ServantLevelCardKeys.value), findsNothing);
    });

    for (final dark in [false, true]) {
      final theme = dark ? 'dark' : 'light';

      testWidgets('its words and «تعديل» read on its card ($theme)', (
        tester,
      ) async {
        await SpiritualNotebookTestApp.pump(
          tester,
          ServantLevelCard(level: 3, part: 2, onEdit: () {}),
          theme: NotebookContrast.appTheme(dark: dark),
        );

        final labels = [
          find.byKey(ServantLevelCardKeys.editLabel),
          find.byKey(ServantLevelCardKeys.title),
          find.byKey(ServantLevelCardKeys.value),
        ];

        expect(
          [
            for (final label in labels)
              NotebookContrast.textColorOf(tester, label).contrastAgainst(
                NotebookContrast.surfaceUnder(
                  tester,
                  find.byKey(ServantLevelCardKeys.title),
                ),
              ),
          ],
          everyElement(greaterThanOrEqualTo(ContrastRatio.readableTextRatio)),
        );
      });
    }

    for (final width in [320.0, 360.0]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets('a long level name fits at $width wide, text $scale', (
          tester,
        ) async {
          tester.view
            ..physicalSize = Size(width, 700)
            ..devicePixelRatio = 1;
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(tester.view.reset);
          addTearDown(
            tester.platformDispatcher.clearTextScaleFactorTestValue,
          );

          await SpiritualNotebookTestApp.pump(
            tester,
            ListView(
              children: [
                ServantLevelCard(
                  level: 3,
                  part: 2,
                  levelName: longName,
                  isSaving: true,
                  onEdit: () {},
                ),
              ],
            ),
            theme: NotebookContrast.appTheme(dark: false),
          );

          final edit = tester.getSize(
            find.byKey(ServantLevelCardKeys.edit),
          );
          expect(tester.takeException(), isNull);
          expect(edit.height, greaterThanOrEqualTo(48));
          expect(edit.width, greaterThanOrEqualTo(48));
        });
      }
    }

    testWidgets('at 320 wide with text 2 its title stays on one line', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      Future<double> titleHeightAt(double width) async {
        tester.view.physicalSize = Size(width, 700);
        await SpiritualNotebookTestApp.pump(
          tester,
          ListView(
            children: [
              ServantLevelCard(level: 3, part: 2, onEdit: () {}),
            ],
          ),
          theme: NotebookContrast.appTheme(dark: false),
        );

        return tester.getSize(find.byKey(ServantLevelCardKeys.title)).height;
      }

      final onOneLine = await titleHeightAt(2000);

      expect(await titleHeightAt(320), onOneLine);
    });

    testWidgets('a screen reader hears «تعديل» as a button for the level', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();

      await SpiritualNotebookTestApp.pump(
        tester,
        ServantLevelCard(level: 3, part: 2, onEdit: () {}),
      );

      expect(
        tester.getSemantics(find.byKey(ServantLevelCardKeys.edit)),
        isSemantics(label: 'تعديل المستوى', isButton: true),
      );
      handle.dispose();
    });
  });
}
