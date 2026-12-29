import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal_category.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal_collection.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/painters/servant_medal_art_painter.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_member_medals_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/theme/spiritual_notebook_colors.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/medal_condition_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/medal_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_medal_art.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_medal_category_chips.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_medal_sections.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_medal_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_medal_tile.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_medals_summary_card.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/medal_fixtures.dart';
import '../../support/pump_spiritual_notebook.dart';

void main() {
  group('ServantMemberMedalsScreen', () {
    const title = 'أوسمة مينا';
    const noneEarned = MedalCollection(
      earned: [],
      locked: [MedalFixtures.streak30],
    );
    const noneLocked = MedalCollection(
      earned: [MedalFixtures.streak7],
      locked: [],
    );

    /// A phone tall enough to lay every section out.
    Future<void> pumpMedals(WidgetTester tester, MedalCollection medals) {
      tester.view.physicalSize = const Size(1080, 6000);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);

      return SpiritualNotebookTestApp.pump(
        tester,
        ServantMemberMedalsScreen(title: title, medals: medals),
        disableAnimations: true,
      );
    }

    String? textOf(WidgetTester tester, Key key) =>
        tester.widget<Text>(find.byKey(key)).data;

    ServantMedalArtPainter painterOf(WidgetTester tester, Key art) =>
        switch (tester
            .widget<CustomPaint>(
              find.descendant(
                of: find.byKey(art),
                matching: find.byKey(ServantMedalArtKeys.art),
              ),
            )
            .painter) {
          final ServantMedalArtPainter painter => painter,
          _ => throw TestFailure('no medal art under $art'),
        };

    SpiritualNotebookColors colorsAt(WidgetTester tester, Key key) =>
        SpiritualNotebookColors.of(tester.element(find.byKey(key)));

    double barValueOf(WidgetTester tester, Key key) =>
        tester
            .widget<LinearProgressIndicator>(
              find.descendant(
                of: find.byKey(key),
                matching: find.byType(LinearProgressIndicator),
                matchRoot: true,
              ),
            )
            .value ??
        0;

    Future<void> tapChip(WidgetTester tester, Key chip) async {
      await tester.ensureVisible(find.byKey(chip));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(chip));
      await tester.pumpAndSettle();
    }

    Future<void> openSheetOf(WidgetTester tester, Medal medal) async {
      await tester.tap(find.byKey(ServantMedalTileKeys.selfFor(medal.key)));
      await tester.pumpAndSettle();
    }

    testWidgets('the summary counts the earned medals of all the Core sent', (
      tester,
    ) async {
      await pumpMedals(tester, MedalFixtures.some);

      expect(textOf(tester, ServantMedalsSummaryCardKeys.count), '٢ من ٥ وسام');
    });

    testWidgets('the summary names the last medal earned and its day', (
      tester,
    ) async {
      await pumpMedals(tester, MedalFixtures.some);

      expect(
        textOf(tester, ServantMedalsSummaryCardKeys.lastEarned),
        'آخر وسام: ${MedalFixtures.complete10.nameIn(t)}، ٣ ديسمبر',
      );
    });

    testWidgets("the summary draws the last earned medal in its grade's "
        'colours', (tester) async {
      await pumpMedals(tester, MedalFixtures.some);

      final painter = painterOf(tester, ServantMedalsSummaryCardKeys.art);
      expect(
        painter.colors,
        colorsAt(
          tester,
          ServantMedalsSummaryCardKeys.art,
        ).medalColorsOf(MedalFixtures.complete10.grade),
      );
      expect(painter.outlined, isFalse);
    });

    testWidgets('with no medal earned the summary says so over an empty '
        'outline', (tester) async {
      await pumpMedals(tester, noneEarned);

      expect(
        find.byKey(ServantMedalsSummaryCardKeys.noneEarned),
        findsOneWidget,
      );
      expect(
        find.byKey(ServantMedalsSummaryCardKeys.lastEarned),
        findsNothing,
      );
      expect(
        painterOf(tester, ServantMedalsSummaryCardKeys.art).outlined,
        isTrue,
      );
    });

    testWidgets('the summary names the medal closest to its goal and what is '
        'left to it', (tester) async {
      await pumpMedals(tester, MedalFixtures.some);

      expect(
        textOf(tester, ServantMedalsSummaryCardKeys.next),
        'الجاي: ${MedalFixtures.complete50.nameIn(t)} · فاضل ٣ أيام',
      );
      expect(
        barValueOf(tester, ServantMedalsSummaryCardKeys.nextBar),
        MedalFixtures.complete50.progress?.ratio,
      );
    });

    testWidgets('with nothing locked the summary names no next medal', (
      tester,
    ) async {
      await pumpMedals(tester, noneLocked);

      expect(find.byKey(ServantMedalsSummaryCardKeys.next), findsNothing);
      expect(find.byKey(ServantMedalsSummaryCardKeys.nextBar), findsNothing);
    });

    testWidgets('the chips are «الكل», then each category that has medals', (
      tester,
    ) async {
      await pumpMedals(tester, MedalFixtures.some);

      expect(find.byKey(ServantMedalCategoryChipsKeys.all), findsOneWidget);
      for (final category in MedalCategory.values) {
        expect(
          find.byKey(ServantMedalCategoryChipsKeys.categoryFor(category)),
          MedalFixtures.some.byCategory.containsKey(category)
              ? findsOneWidget
              : findsNothing,
          reason: category.name,
        );
      }
    });

    testWidgets("a category's chip shows only its section", (tester) async {
      await pumpMedals(tester, MedalFixtures.some);

      await tapChip(
        tester,
        ServantMedalCategoryChipsKeys.categoryFor(MedalCategory.level),
      );

      for (final category in MedalFixtures.some.byCategory.keys) {
        expect(
          find.byKey(ServantMedalSectionsKeys.sectionFor(category)),
          category == MedalCategory.level ? findsOneWidget : findsNothing,
          reason: category.name,
        );
      }
    });

    testWidgets('«الكل» brings every section back', (tester) async {
      await pumpMedals(tester, MedalFixtures.some);

      await tapChip(
        tester,
        ServantMedalCategoryChipsKeys.categoryFor(MedalCategory.level),
      );
      await tapChip(tester, ServantMedalCategoryChipsKeys.all);

      for (final category in MedalFixtures.some.byCategory.keys) {
        expect(
          find.byKey(ServantMedalSectionsKeys.sectionFor(category)),
          findsOneWidget,
          reason: category.name,
        );
      }
    });

    testWidgets('an earned tile shows the day it was earned, with no lock', (
      tester,
    ) async {
      const medal = MedalFixtures.streak7;
      await pumpMedals(tester, MedalFixtures.some);

      expect(
        textOf(tester, ServantMedalTileKeys.detailFor(medal.key)),
        '٢١ نوفمبر',
      );
      expect(
        find.descendant(
          of: find.byKey(ServantMedalTileKeys.artFor(medal.key)),
          matching: find.byKey(ServantMedalArtKeys.lock),
        ),
        findsNothing,
      );
    });

    testWidgets('a locked tile shows its lock and how far along it is', (
      tester,
    ) async {
      const medal = MedalFixtures.streak30;
      await pumpMedals(tester, MedalFixtures.some);

      expect(
        textOf(tester, ServantMedalTileKeys.detailFor(medal.key)),
        '٩ من ٣٠',
      );
      expect(
        barValueOf(tester, ServantMedalTileKeys.barFor(medal.key)),
        medal.progress?.ratio,
      );
      expect(
        find.descendant(
          of: find.byKey(ServantMedalTileKeys.artFor(medal.key)),
          matching: find.byKey(ServantMedalArtKeys.lock),
        ),
        findsOneWidget,
      );
    });

    testWidgets('an earned medal opens its name, grade, what earned it and '
        'its day', (tester) async {
      const medal = MedalFixtures.streak7;
      await pumpMedals(tester, MedalFixtures.some);

      await openSheetOf(tester, medal);

      expect(
        textOf(tester, ServantMedalSheetKeys.name),
        medal.nameIn(t),
      );
      expect(textOf(tester, ServantMedalSheetKeys.grade), 'برونز');
      expect(
        textOf(tester, ServantMedalSheetKeys.earnedBy),
        medal.earnedByIn(t),
      );
      expect(
        textOf(tester, ServantMedalSheetKeys.awardedOn),
        'اتاخد في ٢١ نوفمبر',
      );
      expect(find.byKey(ServantMedalSheetKeys.progress), findsNothing);
    });

    testWidgets('a locked medal opens what earns it and how far along it is', (
      tester,
    ) async {
      const medal = MedalFixtures.streak30;
      await pumpMedals(tester, MedalFixtures.some);

      await openSheetOf(tester, medal);

      expect(
        textOf(tester, ServantMedalSheetKeys.name),
        medal.nameIn(t),
      );
      expect(textOf(tester, ServantMedalSheetKeys.grade), 'فضة');
      expect(
        textOf(tester, ServantMedalSheetKeys.earnedBy),
        medal.condition?.earnedByIn(t),
      );
      expect(
        textOf(tester, ServantMedalSheetKeys.progress),
        'لحد دلوقتي ٩ من ٣٠، فاضل ٢١ يوم',
      );
      expect(find.byKey(ServantMedalSheetKeys.awardedOn), findsNothing);
    });

    testWidgets('a locked level medal whose condition names no level opens '
        'what earns it', (tester) async {
      final medal = LockedMedal.fromJson(const {
        'key': 'level_8',
        'category': 'level',
        'grade': 'diamond',
        'condition': {'type': 'level'},
      });
      await pumpMedals(
        tester,
        MedalCollection(earned: const [], locked: [medal]),
      );

      await openSheetOf(tester, medal);

      expect(
        textOf(tester, ServantMedalSheetKeys.earnedBy),
        medal.condition?.earnedByIn(t),
      );
    });

    testWidgets('a medal the app does not know shows as «وسام» in neutral '
        'colours, never by its raw values', (tester) async {
      const unknown = EarnedMedal(
        key: 'a_medal_added_later',
        category: MedalCategory.other,
        grade: null,
        awardedOn: CairoDay(year: 2026, month: 12, day: 1),
      );
      await pumpMedals(
        tester,
        const MedalCollection(earned: [unknown], locked: []),
      );

      expect(
        textOf(tester, ServantMedalTileKeys.nameFor(unknown.key)),
        'وسام',
      );
      expect(
        painterOf(tester, ServantMedalTileKeys.artFor(unknown.key)).colors,
        colorsAt(
          tester,
          ServantMedalTileKeys.artFor(unknown.key),
        ).medalColorsOf(null),
      );
      expect(
        [
          for (final paragraph in tester.renderObjectList<RenderParagraph>(
            find.descendant(
              of: find.byType(ServantMemberMedalsScreen),
              matching: find.byType(RichText),
            ),
          ))
            paragraph.text.toPlainText(),
        ],
        everyElement(isNot(contains(unknown.key))),
      );
    });
  });
}
