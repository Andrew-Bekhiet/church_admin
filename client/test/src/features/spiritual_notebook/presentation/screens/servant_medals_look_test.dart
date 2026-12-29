import 'dart:convert';

import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal_category.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal_collection.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal_grade.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/painters/servant_medal_art_painter.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_member_medals_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/theme/medal_art_colors.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_medal_art.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_medal_sections.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_medal_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_medal_tile.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_medals_summary_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../contrast_ratio.dart';
import '../../support/digit_dots.dart';
import '../../support/latin_digits.dart';
import '../../support/medal_fixtures.dart';
import '../../support/notebook_contrast.dart';
import '../../support/pump_spiritual_notebook.dart';

/// How the medals page reads: Arabic digits, a 360 dp phone, and colours
/// that show on their cards in both themes.
void main() {
  group('The medals page', () {
    /// The Core's fourteen medals (medal_def), three of them earned.
    final allFourteen = MedalCollection.fromJson(
      jsonDecode('''
        { "earned": [
            { "key": "streak_7", "category": "streak", "grade": "bronze", "awarded_on": "2026-11-21" },
            { "key": "complete_10", "category": "complete_days", "grade": "bronze", "awarded_on": "2026-12-03" },
            { "key": "level_2", "category": "level", "grade": "silver", "awarded_on": "2026-11-02" } ],
          "locked": [
            { "key": "streak_30", "category": "streak", "grade": "silver", "condition": { "type": "longest_streak", "at_least": 30 }, "progress": { "value": 9, "goal": 30 } },
            { "key": "streak_100", "category": "streak", "grade": "gold", "condition": { "type": "longest_streak", "at_least": 100 }, "progress": { "value": 9, "goal": 100 } },
            { "key": "streak_365", "category": "streak", "grade": "diamond", "condition": { "type": "longest_streak", "at_least": 365 }, "progress": { "value": 9, "goal": 365 } },
            { "key": "complete_50", "category": "complete_days", "grade": "silver", "condition": { "type": "complete_days", "at_least": 50 }, "progress": { "value": 12, "goal": 50 } },
            { "key": "complete_200", "category": "complete_days", "grade": "gold", "condition": { "type": "complete_days", "at_least": 200 }, "progress": { "value": 12, "goal": 200 } },
            { "key": "complete_500", "category": "complete_days", "grade": "diamond", "condition": { "type": "complete_days", "at_least": 500 }, "progress": { "value": 12, "goal": 500 } },
            { "key": "tree_seedling", "category": "tree", "grade": "silver", "condition": { "type": "tree_stage", "at_least": 3 }, "progress": { "value": 2, "goal": 3 } },
            { "key": "tree_big", "category": "tree", "grade": "gold", "condition": { "type": "tree_stage", "at_least": 6 }, "progress": { "value": 2, "goal": 6 } },
            { "key": "fruit_1", "category": "fruits", "grade": "bronze", "condition": { "type": "fruits", "at_least": 1 }, "progress": { "value": 0, "goal": 1 } },
            { "key": "fruit_10", "category": "fruits", "grade": "silver", "condition": { "type": "fruits", "at_least": 10 }, "progress": { "value": 0, "goal": 10 } },
            { "key": "level_8", "category": "level", "grade": "diamond", "condition": { "type": "level", "at_least": 8 }, "progress": null } ] }
        ''') as Map<String, dynamic>,
    );

    /// One earned medal of each grade.
    const everyGrade = MedalCollection(
      earned: [
        MedalFixtures.streak7,
        EarnedMedal(
          key: 'streak_30',
          category: MedalCategory.streak,
          grade: MedalGrade.silver,
          awardedOn: CairoDay(year: 2026, month: 12, day: 1),
        ),
        EarnedMedal(
          key: 'streak_100',
          category: MedalCategory.streak,
          grade: MedalGrade.gold,
          awardedOn: CairoDay(year: 2026, month: 12, day: 2),
        ),
        EarnedMedal(
          key: 'streak_365',
          category: MedalCategory.streak,
          grade: MedalGrade.diamond,
          awardedOn: CairoDay(year: 2026, month: 12, day: 3),
        ),
      ],
      locked: [MedalFixtures.level8],
    );

    /// A phone [width] dp wide, tall enough to lay every section out.
    Future<void> pumpMedals(
      WidgetTester tester,
      MedalCollection medals, {
      double width = 390,
      ThemeData? theme,
    }) {
      tester.view.physicalSize = Size(width * 3, 9000);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);

      return SpiritualNotebookTestApp.pump(
        tester,
        ServantMemberMedalsScreen(title: 'أوسمتي', medals: medals),
        disableAnimations: true,
        theme: theme,
      );
    }

    Future<void> openSheetOf(WidgetTester tester, Medal medal) async {
      await tester.tap(find.byKey(ServantMedalTileKeys.selfFor(medal.key)));
      await tester.pumpAndSettle();
    }

    /// Each text under [finder] that does not reach 4.5:1 on its surface.
    List<String> unreadableUnder(WidgetTester tester, Finder finder) {
      final texts = find.descendant(of: finder, matching: find.byType(Text));

      return [
        for (int index = 0; index < texts.evaluate().length; index++)
          if (texts.at(index) case final text
              when NotebookContrast.textColorOf(tester, text).contrastAgainst(
                    NotebookContrast.surfaceUnder(tester, text),
                  ) <
                  ContrastRatio.readableTextRatio)
            tester.widget<Text>(text).data ?? '',
      ];
    }

    MedalArtColors artColorsOf(WidgetTester tester, Key art) => switch (tester
        .widget<CustomPaint>(
          find.descendant(
            of: find.byKey(art),
            matching: find.byKey(ServantMedalArtKeys.art),
          ),
        )
        .painter) {
      final ServantMedalArtPainter painter => painter.colors,
      _ => throw TestFailure('no medal art under $art'),
    };

    testWidgets('writes every figure in Arabic digits, with no «·» next to '
        'one', (tester) async {
      await pumpMedals(tester, allFourteen);

      expect(
        LatinDigits.textsUnder(tester, find.byType(ServantMemberMedalsScreen)),
        isEmpty,
      );
      expect(
        DigitDots.textsUnder(tester, find.byType(ServantMemberMedalsScreen)),
        isEmpty,
      );
    });

    testWidgets("writes every figure of a medal's sheet in Arabic digits, "
        'with no «·» next to one', (tester) async {
      await pumpMedals(tester, allFourteen);

      await openSheetOf(tester, allFourteen.locked.first);

      expect(
        LatinDigits.textsUnder(tester, find.byType(ServantMedalSheet)),
        isEmpty,
      );
      expect(
        DigitDots.textsUnder(tester, find.byType(ServantMedalSheet)),
        isEmpty,
      );
    });

    testWidgets('fits a 360 dp phone, sheet included, with nothing '
        'overflowing', (tester) async {
      await pumpMedals(tester, allFourteen, width: 360);
      await openSheetOf(tester, allFourteen.locked.first);

      expect(tester.takeException(), isNull);
    });

    for (final dark in [false, true]) {
      final theme = dark ? 'dark' : 'light';

      testWidgets('every line of the summary and the sections reads on its '
          'card ($theme)', (tester) async {
        await pumpMedals(
          tester,
          allFourteen,
          theme: NotebookContrast.appTheme(dark: dark),
        );

        expect(
          unreadableUnder(tester, find.byType(ServantMedalsSummaryCard)),
          isEmpty,
        );
        expect(
          unreadableUnder(tester, find.byType(ServantMedalSections)),
          isEmpty,
        );
      });

      testWidgets("every line of a medal's sheet reads on it ($theme)", (
        tester,
      ) async {
        await pumpMedals(
          tester,
          allFourteen,
          theme: NotebookContrast.appTheme(dark: dark),
        );

        await openSheetOf(tester, allFourteen.locked.first);

        expect(
          unreadableUnder(tester, find.byType(ServantMedalSheet)),
          isEmpty,
        );
      });

      testWidgets('every bar fills in a colour that shows on its card and '
          'its track ($theme)', (tester) async {
        await pumpMedals(
          tester,
          allFourteen,
          theme: NotebookContrast.appTheme(dark: dark),
        );

        final bars = find.byType(LinearProgressIndicator);
        expect(bars, findsWidgets);
        for (int index = 0; index < bars.evaluate().length; index++) {
          final bar = bars.at(index);
          final (:fill, :track) = NotebookContrast.barColorsOf(tester, bar);
          expect(
            fill.contrastAgainst(NotebookContrast.surfaceUnder(tester, bar)),
            greaterThanOrEqualTo(NotebookContrast.forGraphics),
            reason: 'bar $index on its card',
          );
          expect(
            fill.contrastAgainst(track),
            greaterThanOrEqualTo(NotebookContrast.forGraphics),
            reason: 'bar $index on its track',
          );
        }
      });

      testWidgets("a locked medal's lock shows on its muted disc ($theme)", (
        tester,
      ) async {
        const medal = MedalFixtures.level8;
        await pumpMedals(
          tester,
          everyGrade,
          theme: NotebookContrast.appTheme(dark: dark),
        );

        final art = find.byKey(ServantMedalTileKeys.artFor(medal.key));
        final lock = tester.widget<Icon>(
          find.descendant(
            of: art,
            matching: find.byKey(ServantMedalArtKeys.lock),
          ),
        );
        expect(
          lock.color?.contrastAgainst(
            artColorsOf(tester, ServantMedalTileKeys.artFor(medal.key)).disc,
          ),
          greaterThanOrEqualTo(NotebookContrast.forGraphics),
        );
      });

      testWidgets('the empty outline shows on its card ($theme)', (
        tester,
      ) async {
        await pumpMedals(
          tester,
          const MedalCollection(earned: [], locked: [MedalFixtures.level8]),
          theme: NotebookContrast.appTheme(dark: dark),
        );

        final art = find.byKey(ServantMedalsSummaryCardKeys.art);
        final card = NotebookContrast.surfaceUnder(tester, art);
        final outline = artColorsOf(tester, ServantMedalsSummaryCardKeys.art);
        expect(
          outline.disc.contrastAgainst(card),
          greaterThanOrEqualTo(NotebookContrast.forGraphics),
        );
      });
    }

    testWidgets("every grade's disc and ribbon show on the dark card", (
      tester,
    ) async {
      await pumpMedals(
        tester,
        everyGrade,
        theme: NotebookContrast.appTheme(dark: true),
      );

      for (final medal in everyGrade.earned) {
        final artKey = ServantMedalTileKeys.artFor(medal.key);
        final card = NotebookContrast.surfaceUnder(
          tester,
          find.byKey(artKey),
        );
        final colors = artColorsOf(tester, artKey);
        expect(
          colors.disc.contrastAgainst(card),
          greaterThanOrEqualTo(NotebookContrast.forGraphics),
          reason: '${medal.grade} disc',
        );
        expect(
          colors.ribbon.contrastAgainst(card),
          greaterThanOrEqualTo(NotebookContrast.forGraphics),
          reason: '${medal.grade} ribbon',
        );
      }
    });
  });
}
