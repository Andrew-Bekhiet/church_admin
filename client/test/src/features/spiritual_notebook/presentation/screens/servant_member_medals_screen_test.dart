import 'package:church_admin/church_admin.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../contrast_ratio.dart';
import '../../support/notebook_contrast.dart';
import '../../support/pump_spiritual_notebook.dart';

void main() {
  group('ServantMemberMedalsScreen', () {
    const earned = EarnedMedal(
      key: 'streak_7',
      category: 'streak',
      grade: 'bronze',
      awardedOn: '2026-11-21',
    );
    const locked = LockedMedal(
      key: 'complete_50',
      category: 'complete_days',
      grade: 'silver',
      progress: MedalProgress(value: 47, goal: 50),
    );
    const unknown = LockedMedal(
      key: 'a_medal_added_later',
      category: 'something_new',
      grade: 'platinum',
    );

    String? textOf(WidgetTester tester, Key key) =>
        tester.widget<Text>(find.byKey(key)).data;

    testWidgets('medals are named from the catalog by their Core key', (
      tester,
    ) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        const ServantMemberMedalsScreen(
          title: 'أوسمة مينا',
          medals: MedalCollection(earned: [earned], locked: [locked]),
        ),
      );

      expect(
        textOf(tester, ServantEarnedMedalTileKeys.nameFor(earned.key)),
        CoreMedal.of(earned.key).name,
      );
      expect(
        textOf(tester, ServantLockedMedalTileKeys.nameFor(locked.key)),
        CoreMedal.of(locked.key).name,
      );
    });

    testWidgets('a medal the app does not know never shows its raw key', (
      tester,
    ) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        const ServantMemberMedalsScreen(
          title: 'أوسمة مينا',
          medals: MedalCollection(earned: [], locked: [unknown]),
        ),
      );

      expect(
        textOf(tester, ServantLockedMedalTileKeys.nameFor(unknown.key)),
        CoreMedal.unknown.name,
      );
      final shownTexts = [
        for (final paragraph in tester.renderObjectList<RenderParagraph>(
          find.descendant(
            of: find.byType(ServantMemberMedalsScreen),
            matching: find.byType(RichText),
          ),
        ))
          paragraph.text.toPlainText(),
      ];
      expect(
        shownTexts,
        everyElement(
          isNot(
            anyOf(
              contains(unknown.key),
              contains(unknown.category),
              contains(unknown.grade),
            ),
          ),
        ),
      );
    });

    for (final dark in [false, true]) {
      testWidgets(
        'every bar fills in a colour that shows on its card and its track '
        '(${dark ? 'dark' : 'light'})',
        (tester) async {
          await SpiritualNotebookTestApp.pump(
            tester,
            const ServantMemberMedalsScreen(
              title: 'أوسمة مينا',
              medals: MedalCollection(earned: [earned], locked: [locked]),
            ),
            theme: NotebookContrast.appTheme(dark: dark),
          );

          final bars = find.byType(LinearProgressIndicator);
          expect(bars, findsNWidgets(2));
          for (final index in [0, 1]) {
            final bar = bars.at(index);
            final (:fill, :track) = NotebookContrast.barColorsOf(tester, bar);
            expect(
              fill.contrastAgainst(NotebookContrast.surfaceUnder(tester, bar)),
              greaterThanOrEqualTo(NotebookContrast.forGraphics),
            );
            expect(
              fill.contrastAgainst(track),
              greaterThanOrEqualTo(NotebookContrast.forGraphics),
            );
          }
        },
      );
    }
  });
}
