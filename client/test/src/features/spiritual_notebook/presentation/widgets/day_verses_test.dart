import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_verses.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/item_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/progress_snapshot.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/day_item_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/member_day_mark_row.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_day_verses.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_notebook_day_section.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_prayer_buttons.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/notebook_contrast.dart';
import '../../support/pump_spiritual_notebook.dart';
import '../../support/tap_key.dart';

void main() {
  const verses = DayItem(
    key: 'v_0a0b0c0d',
    type: CoreItemType.check,
    target: 1,
    value: 0,
    core: false,
    title: 'إنجيل متى ٥: ١ لـ ٤',
    verses: DayVerses(
      book: 'MAT',
      bookName: 'إنجيل متى',
      chapter: 5,
      fromVerse: 1,
      toVerse: 4,
      message: 'اقرا بهدوء',
    ),
    source: ItemSource(
      kind: RuleSource.cohort,
      cohortId: 'service-1',
      cohortName: 'ثانوي',
      ruleId: 'rule-1',
      setByName: 'أبونا',
    ),
  );
  const visit = DayItem(
    key: 'c_0a1b2c3d',
    type: CoreItemType.check,
    target: 1,
    value: 0,
    core: false,
    title: 'زيارة مريض',
  );

  late List<(String, int)> marks;

  setUp(() => marks = []);

  Future<void> pumpDay(
    WidgetTester tester,
    List<DayItem> items, {
    bool editable = true,
    ThemeData? theme,
  }) => SpiritualNotebookTestApp.pump(
    tester,
    SingleChildScrollView(
      child: ServantNotebookDaySection(
        dayView: DayView(
          day: '2026-12-27',
          editable: editable,
          complete: false,
          items: items,
          progress: ProgressSnapshot.fromJson(const {}),
        ),
        dayName: 'النهارده',
        onMarkItem: (key, value) => marks.add((key, value)),
        onRecordCommunion: () {},
      ),
    ),
    theme: theme,
  );

  String? textOf(WidgetTester tester, Key key) =>
      tester.widget<Text>(find.byKey(key)).data;

  final mark = find.byKey(ServantPrayerButtonsKeys.buttonFor(verses.key));

  group("Verses in the servant's day", () {
    testWidgets('show the verses, the message and who put them there', (
      tester,
    ) async {
      await pumpDay(tester, const [verses]);

      expect(
        (
          textOf(tester, ServantDayVersesKeys.versesFor(verses.key)),
          textOf(tester, ServantDayVersesKeys.messageFor(verses.key)),
          textOf(tester, ServantDayVersesKeys.noteFor(verses.key)),
        ),
        ('إنجيل متى ٥: ١ لـ ٤', 'اقرا بهدوء', verses.cohortSourceBriefIn(t)),
      );
    });

    testWidgets('are not repeated among the other items', (tester) async {
      await pumpDay(tester, const [verses, visit]);

      expect(
        find.descendant(
          of: find.byKey(ServantNotebookDaySectionKeys.prayers),
          matching: mark,
        ),
        findsNothing,
      );
      expect(
        find.descendant(
          of: find.byKey(ServantNotebookDaySectionKeys.prayers),
          matching: find.byKey(ServantPrayerButtonsKeys.buttonFor(visit.key)),
        ),
        findsOneWidget,
      );
    });

    testWidgets('are marked done by their button', (tester) async {
      await pumpDay(tester, const [verses]);

      await tester.tapKey(ServantPrayerButtonsKeys.buttonFor(verses.key));

      expect(marks, [(verses.key, 1)]);
    });

    testWidgets('once done show it, and a tap takes the mark back', (
      tester,
    ) async {
      await pumpDay(tester, [verses.copyWith(value: 1)]);

      expect(
        find.byKey(ServantPrayerButtonsKeys.checkFor(verses.key)),
        findsOneWidget,
      );
      await tester.tapKey(ServantPrayerButtonsKeys.buttonFor(verses.key));

      expect(marks, [(verses.key, 0)]);
    });

    testWidgets('on a closed day take no mark', (tester) async {
      await pumpDay(tester, const [verses], editable: false);

      await tester.tapKey(ServantPrayerButtonsKeys.buttonFor(verses.key));

      expect(marks, isEmpty);
    });

    testWidgets('are absent from a day without them', (tester) async {
      await pumpDay(tester, const [visit]);

      expect(find.byKey(ServantNotebookDaySectionKeys.verses), findsNothing);
    });

    for (final dark in [false, true]) {
      testWidgets('once done stay readable, dark: $dark', (tester) async {
        // The guideline reads the most frequent pixel, and Linux draws small
        // Arabic text without one in its full colour.
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        await pumpDay(
          tester,
          [verses.copyWith(value: 1)],
          theme: NotebookContrast.appTheme(dark: dark),
        );

        await expectLater(tester, meetsGuideline(textContrastGuideline));
      });

      testWidgets('with a long message fit 320 wide with text twice the size, '
          'dark: $dark', (tester) async {
        tester.view
          ..physicalSize = const Size(320, 2400)
          ..devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final message = 'اقرا على مهلك\nواكتب آية ' * 8;

        await pumpDay(
          tester,
          [
            verses.copyWith(
              verses: DayVerses(
                book: 'MAT',
                chapter: 5,
                fromVerse: 1,
                toVerse: 4,
                message: message,
              ),
            ),
          ],
          theme: NotebookContrast.appTheme(dark: dark),
        );

        expect(tester.takeException(), isNull);
        expect(
          textOf(tester, ServantDayVersesKeys.messageFor(verses.key)),
          message,
        );
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      });
    }
  });

  testWidgets("a member's day reads the item as its verses", (tester) async {
    await SpiritualNotebookTestApp.pump(
      tester,
      const MemberDayMarkRow(
        item: DayItem(
          key: 'v_0a0b0c0d',
          type: CoreItemType.check,
          target: 1,
          value: 0,
          core: false,
          verses: DayVerses(
            book: 'MAT',
            bookName: 'إنجيل متى',
            chapter: 5,
            fromVerse: 3,
            toVerse: 3,
          ),
        ),
        knownCohorts: [],
      ),
    );

    expect(
      textOf(tester, MemberDayMarkRowKeys.nameFor('v_0a0b0c0d')),
      'إنجيل متى ٥: ٣',
    );
  });
}
