import 'package:church_admin/church_admin.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../contrast_ratio.dart';
import '../../support/medal_fixtures.dart';
import '../../support/notebook_contrast.dart';
import '../../support/pump_spiritual_notebook.dart';

void main() {
  const classCohort = CoreCohort(
    id: 'cohort-1',
    ref: 'cls:class-1',
    name: 'فصل رابعة',
    kind: CoreCohortKind.classCohort,
    deleted: false,
  );
  final summary = CohortSummary.fromJson(const {
    'cohort_id': 'cohort-1',
    'day': '2026-12-01',
    'items': [
      {
        'person_ref': 'person-1',
        'linked': true,
        'marked_today': true,
        'complete_days_7d': 6,
        'days_7d': [true, true, true, false, true, true, true],
        'streak': 25,
        'level': 3,
        'tree': {'stage': 3, 'shape': 'sprout'},
        'tree_thirst_state': 'watered',
      },
      {
        'person_ref': 'person-2',
        'linked': true,
        'complete_days_7d': 3,
        'needs_encouragement': true,
        'tree': {
          'stage': 2,
          'shape': 'seed',
          'thirsty_since': '2026-11-29T22:00:00.000Z',
        },
        'tree_thirst_state': 'thirsty',
      },
      {'person_ref': 'person-3', 'linked': false},
    ],
  });

  void useATallView(WidgetTester tester) {
    tester.view
      ..physicalSize = const Size(400, 2000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  for (final dark in [false, true]) {
    final theme = dark ? 'dark' : 'light';

    testWidgets('every line of «المتابعة» reads on its card ($theme)', (
      tester,
    ) async {
      useATallView(tester);

      await SpiritualNotebookTestApp.pump(
        tester,
        ServantCohortContent(
          cohort: classCohort,
          state: ServantCohortLoaded(
            cohortId: classCohort.id,
            summary: summary,
            directory: {
              for (final member in summary.items)
                member.personRef: ResolvedPersonInfo(
                  personRef: member.personRef,
                  displayName: 'مينا عادل',
                ),
            },
            filter: ServantCohortFilter.all,
          ),
          onRefresh: () async {},
          onFilterSelected: (_) {},
          onMemberTap: (_) {},
          onEncourageAll: () {},
          onOpenLeaderboard: () {},
        ),
        theme: NotebookContrast.appTheme(dark: dark),
      );

      expect(
        _ReadableText.unreadableUnder(
          tester,
          find.byType(ServantCohortContent),
        ),
        isEmpty,
      );
    });

    testWidgets(
      '«شجّع المحتاجين» stands out from the page and reads ($theme)',
      (
        tester,
      ) async {
        useATallView(tester);
        final appTheme = NotebookContrast.appTheme(dark: dark);

        await SpiritualNotebookTestApp.pump(
          tester,
          ServantCohortContent(
            cohort: classCohort,
            state: ServantCohortLoaded(
              cohortId: classCohort.id,
              summary: summary,
              directory: const {},
              filter: ServantCohortFilter.all,
            ),
            onRefresh: () async {},
            onFilterSelected: (_) {},
            onMemberTap: (_) {},
            onEncourageAll: () {},
          ),
          theme: appTheme,
        );

        final label = find.descendant(
          of: find.byKey(ServantCohortContentKeys.encourageAllButton),
          matching: find.byType(Text),
        );
        final button = NotebookContrast.surfaceUnder(tester, label);
        expect(
          button.contrastAgainst(appTheme.scaffoldBackgroundColor),
          greaterThanOrEqualTo(NotebookContrast.forGraphics),
          reason: 'the button on the page',
        );
        expect(
          NotebookContrast.textColorOf(tester, label).contrastAgainst(button),
          greaterThanOrEqualTo(ContrastRatio.readableTextRatio),
          reason: 'its label',
        );
      },
    );

    for (final canSetRule in [true, false]) {
      testWidgets("every line of a member's rule reads on its card ($theme, "
          "${canSetRule ? 'editor' : 'read'})", (tester) async {
        useATallView(tester);
        const item = RuleItem(
          key: 'jesus_prayer',
          type: CoreItemType.count,
          target: 30,
          core: false,
        );
        // His class's rule adds it: beside the editor it shows apart, read
        // only it shows in its weekday, with where it comes from.
        final classItem = RuleItem(
          key: 'r_0000abcd',
          type: CoreItemType.count,
          target: 1,
          core: false,
          reading: const ReadingSpec(
            book: 'ACT',
            bookName: 'أعمال الرسل',
            fromChapter: 1,
            toChapter: 28,
          ),
          source: ItemSource(
            kind: RuleSource.cohort,
            cohortId: classCohort.id,
            cohortName: classCohort.name,
            ruleId: 'rule-1',
            setByName: 'بيشوي سمير',
          ),
        );

        await SpiritualNotebookTestApp.pump(
          tester,
          ServantMemberRuleView(
            state: ServantMemberRuleLoaded(
              today: const CairoDay(year: 2026, month: 12, day: 1),
              rule: RuleView(
                source: RuleSource.personal,
                setByKind: 'account',
                setByName: 'أبونا مينا',
                effectiveDate: '2026-11-21',
                weekdays: [
                  RuleWeekday(weekday: 0, items: [item, classItem]),
                ],
                offeredItems: const [item],
                upcoming: const RuleView(
                  source: RuleSource.personal,
                  setByKind: 'account',
                  effectiveDate: '2026-12-14',
                  weekdays: [],
                  offeredItems: [],
                ),
              ),
              canSetRule: canSetRule,
            ),
            displayName: 'ماركو مينا',
            knownCohorts: const [classCohort],
          ),
          theme: NotebookContrast.appTheme(dark: dark),
        );

        expect(
          _ReadableText.unreadableUnder(
            tester,
            find.byType(ServantMemberRuleView),
          ),
          isEmpty,
        );
      });
    }

    testWidgets('every line of the points board reads on its card ($theme)', (
      tester,
    ) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        SingleChildScrollView(
          child: ServantLeaderboardBoard(
            data: LeaderboardData(
              period: LeaderboardPeriod.year,
              studyYears: const [4],
              items: [
                for (int rank = 1; rank <= 4; rank++)
                  LeaderboardEntry(
                    rank: rank,
                    name: 'مخدوم',
                    points: 120 - rank,
                    me: false,
                    parts: LeaderboardParts.fromJson(const {}),
                  ),
              ],
            ),
            onEntryTap: (_) {},
          ),
        ),
        theme: NotebookContrast.appTheme(dark: dark),
      );

      expect(
        _ReadableText.unreadableUnder(
          tester,
          find.byType(ServantLeaderboardBoard),
        ),
        isEmpty,
      );
    });

    testWidgets("a member's seven days show on his card ($theme)", (
      tester,
    ) async {
      useATallView(tester);
      final member = summary.items.first;

      await SpiritualNotebookTestApp.pump(
        tester,
        ServantCohortContent(
          cohort: classCohort,
          state: ServantCohortLoaded(
            cohortId: classCohort.id,
            summary: summary,
            directory: const {},
            filter: ServantCohortFilter.all,
          ),
          onRefresh: () async {},
          onFilterSelected: (_) {},
          onMemberTap: (_) {},
        ),
        theme: NotebookContrast.appTheme(dark: dark),
      );

      for (final (index, complete) in member.lastDays.indexed) {
        final cell = find.descendant(
          of: find.byKey(ServantMemberTileKeys.lastDaysFor(member.personRef)),
          matching: find.byKey(ServantSevenDayStripKeys.cellFor(index)),
        );
        final decoration =
            tester.widget<DecoratedBox>(cell).decoration as BoxDecoration;
        final drawn = complete
            ? decoration.color
            : decoration.border?.top.color;
        expect(
          drawn?.contrastAgainst(NotebookContrast.surfaceUnder(tester, cell)),
          greaterThanOrEqualTo(NotebookContrast.forGraphics),
          reason: 'day $index',
        );
      }
    });

    testWidgets("every line of a member's page reads on its card ($theme)", (
      tester,
    ) async {
      useATallView(tester);

      await SpiritualNotebookTestApp.pump(
        tester,
        ServantMemberContent(
          person: const ResolvedPersonInfo(
            personRef: 'person-1',
            displayName: 'ماركو مينا',
            phone: '01200000000',
            birthDate: '2012-05-01',
          ),
          summary: const PersonSummary(
            personRef: 'person-1',
            linked: true,
            needsEncouragement: false,
            level: 3,
            part: 2,
            streak: 19,
            medals: 14,
            completeDaysLast7: 5,
            lastCommunion: '2026-11-15',
          ),
          lastSevenDays: const [
            DayRangeItem(day: '2026-11-25', complete: true, marked: true),
          ],
          medals: MedalFixtures.some,
          isSendingEncouragement: false,
          encouragementSent: true,
          onRefresh: () async {},
          onSendEncouragement: () {},
          onOpenMedals: () {},
          onOpenRule: () {},
          answers: const PersonAnswersHidden(),
          onRetryAnswers: () {},
          onOpenAnswers: () {},
          onDaySelected: (_) {},
          onCall: (_) {},
        ),
        theme: NotebookContrast.appTheme(dark: dark),
      );

      expect(
        _ReadableText.unreadableUnder(
          tester,
          find.byType(ServantMemberContent),
        ),
        isEmpty,
      );
    });
  }
}

/// Every text under a widget against the colour it is drawn on: the nearest
/// box above it that paints one (a card, a tree chip, a banner), blended
/// over what is under it when that colour is see-through. Buttons and
/// filter chips take the app theme's colours, the same on every screen, and
/// are left to it.
abstract final class _ReadableText {
  /// WCAG 2.x: text of 24 px, or bold text of 18.66 px, is large.
  static const double _largeTextSize = 24;
  static const double _largeBoldTextSize = 18.66;

  /// Each text under [finder] that does not reach WCAG's contrast for its
  /// size, with its ratio; icons are left out.
  static List<String> unreadableUnder(WidgetTester tester, Finder finder) => [
    for (final element
        in find
            .descendant(of: finder, matching: find.byType(RichText))
            .evaluate())
      if (element.renderObject case final RenderParagraph paragraph
          when !_isIcon(paragraph) && !_isInThemedControl(element))
        if (_ratioOf(element, paragraph) case final ratio
            when ratio < _needed(paragraph))
          '«${paragraph.text.toPlainText()}» ${ratio.toStringAsFixed(2)}',
  ];

  static bool _isIcon(RenderParagraph paragraph) =>
      paragraph.text.style?.fontFamily?.contains('Material') ?? false;

  static bool _isInThemedControl(Element element) {
    bool isInControl = false;
    element.visitAncestorElements((ancestor) {
      isInControl =
          ancestor.widget is ButtonStyleButton || ancestor.widget is RawChip;

      return !isInControl;
    });

    return isInControl;
  }

  static double _needed(RenderParagraph paragraph) {
    final style = paragraph.text.style;
    final size = style?.fontSize ?? 14;
    final bold = (style?.fontWeight ?? FontWeight.normal).value >= 700;

    return size >= _largeTextSize || (bold && size >= _largeBoldTextSize)
        ? NotebookContrast.forGraphics
        : ContrastRatio.readableTextRatio;
  }

  static double _ratioOf(Element element, RenderParagraph paragraph) {
    final color =
        paragraph.text.style?.color ??
        DefaultTextStyle.of(element).style.color ??
        Colors.black;

    return color.contrastAgainst(_surfaceUnder(element));
  }

  static Color _surfaceUnder(Element element) {
    final layers = <Color>[];
    element.visitAncestorElements((ancestor) {
      final painted = switch (ancestor.widget) {
        Material(:final color?, :final type)
            when type != MaterialType.transparency =>
          color,
        DecoratedBox(decoration: BoxDecoration(:final color?)) ||
        DecoratedBox(decoration: ShapeDecoration(:final color?)) ||
        ColoredBox(:final color) => color,
        _ => null,
      };
      if (painted != null) layers.add(painted);

      return painted == null || painted.a < 1;
    });

    return layers.reversed.fold(
      Colors.white,
      (under, layer) => Color.alphaBlend(layer, under),
    );
  }
}
