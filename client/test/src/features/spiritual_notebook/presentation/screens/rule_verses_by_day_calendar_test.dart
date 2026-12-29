import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_group_rules_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/add_rule_item_choice.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_feature.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/new_rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/verses_way.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/dated_passage_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/group_rule_editor_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/rule_verses_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/add_rule_item_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/bible_book_picker.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/dated_passage_fields.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/dated_verses_fields.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../utils.dart';
import '../../support/fake_core_server.dart';
import '../../support/group_rule_editor_screen_harness.dart';
import '../../support/pump_spiritual_notebook.dart';
import '../../support/tap_key.dart';

void main() {
  const openSheet = ValueKey(#openSheet);
  const booksPath = '/v1/bible/books';
  const countsPath = '/v1/bible/verse-counts';
  final noon = Clock.fixed(DateTime.utc(2026, 12, 26, 10));
  const startsOn = CairoDay(year: 2026, month: 12, day: 27);
  const sunday = CairoDay(year: 2026, month: 12, day: 27);
  const monday = CairoDay(year: 2026, month: 12, day: 28);
  const books = FakeCoreReply(200, {
    'items': [
      {'code': 'MAT', 'name': 'إنجيل متى', 'chapters': 28, 'testament': 'nt'},
    ],
  });
  const counts = FakeCoreReply(200, {
    'items': [
      {
        'code': 'MAT',
        'verse_counts': [25, 23, 17, 25, 48],
      },
    ],
  });

  late FakeCoreServer server;
  late List<NewVersesItem?> closedWith;

  setUpAll(() => initializeDateFormatting('ar_EG'));
  setUp(() {
    server = FakeCoreServer()
      ..reply(booksPath, [books])
      ..reply(countsPath, [counts]);
    closedWith = [];
    initGlobalProviderContainer([
      coreGroupRulesApiProvider.overrideWithValue(
        CoreGroupRulesApi(http: server.httpClient),
      ),
    ]);
  });
  tearDown(defaultTearDown);

  Future<void> open(
    WidgetTester tester, {
    bool isOwn = false,
    CairoDay? endsOn,
    ThemeData? theme,
  }) async {
    await SpiritualNotebookTestApp.pump(
      tester,
      Builder(
        builder: (context) => TextButton(
          key: openSheet,
          onPressed: () async => closedWith.add(
            await RuleVersesSheet.showNew(
              context,
              isOwn: isOwn,
              startsOn: startsOn,
              endsOn: endsOn,
            ),
          ),
          child: const Text('+'),
        ),
      ),
      theme: theme,
    );
    await tester.tapKey(openSheet);
    await tester.tapKey(RuleVersesSheetKeys.wayFor(VersesWay.byDay));
  }

  Future<void> chooseDate(WidgetTester tester, CairoDay day) async {
    await tester.tapKey(DatedPassageFieldsKeys.date);
    Navigator.of(
      tester.element(find.byType(DatePickerDialog)),
    ).pop(DateTime(day.year, day.month, day.day));
    await tester.pumpAndSettle();
  }

  Future<void> type(WidgetTester tester, Key key, String text) async {
    await tester.ensureVisible(find.byKey(key));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(key), text);
    await tester.pumpAndSettle();
  }

  Future<void> fillDay(
    WidgetTester tester, {
    CairoDay date = sunday,
    String from = '1',
    String to = '4',
  }) async {
    await chooseDate(tester, date);
    await tester.tapKey(BibleBookPickerKeys.bookFor('MAT'));
    await type(tester, DatedPassageFieldsKeys.chapter, '٥');
    await type(tester, DatedPassageFieldsKeys.from, from);
    await type(tester, DatedPassageFieldsKeys.to, to);
  }

  Future<void> addDay(
    WidgetTester tester, {
    CairoDay date = sunday,
    String from = '1',
    String to = '4',
  }) async {
    await tester.tapKey(DatedVersesFieldsKeys.add);
    await fillDay(tester, date: date, from: from, to: to);
    await tester.tapKey(DatedPassageSheetKeys.submit);
  }

  bool isEnabled(WidgetTester tester, Key key) =>
      tester.widget<ButtonStyleButton>(find.byKey(key)).onPressed != null;

  testWidgets('the calendar offers the dates the rule covers', (tester) async {
    await withClock(noon, () async {
      await open(
        tester,
        endsOn: const CairoDay(year: 2027, month: 1, day: 31),
      );
      await tester.tapKey(DatedVersesFieldsKeys.add);

      await tester.tapKey(DatedPassageFieldsKeys.date);

      final picker = tester.widget<DatePickerDialog>(
        find.byType(DatePickerDialog),
      );
      expect(picker.firstDate, DateTime(2026, 12, 27));
      expect(picker.lastDate, DateTime(2027, 1, 31));
    });
  });

  testWidgets('a second tap on the date opens one calendar', (tester) async {
    await withClock(noon, () async {
      await open(tester);
      await tester.tapKey(DatedVersesFieldsKeys.add);
      await tester.ensureVisible(find.byKey(DatedPassageFieldsKeys.date));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(DatedPassageFieldsKeys.date));
      await tester.tap(
        find.byKey(DatedPassageFieldsKeys.date),
        warnIfMissed: false,
      );
      await tester.pumpAndSettle();

      expect(find.byType(DatePickerDialog), findsOneWidget);
    });
  });

  testWidgets('a rule that ended takes no date', (tester) async {
    await withClock(noon, () async {
      await open(
        tester,
        endsOn: const CairoDay(year: 2026, month: 12, day: 26),
      );

      expect(isEnabled(tester, DatedVersesFieldsKeys.add), isFalse);
      expect(find.byKey(DatedVersesFieldsKeys.noDates), findsOneWidget);
    });
  });

  testWidgets('a class rule that ends offers no date after its end', (
    tester,
  ) async {
    const cohort = CoreCohort(
      id: 'cohort-1',
      ref: 'cls:class-1',
      name: 'فصل رابعة',
      kind: CoreCohortKind.classCohort,
      deleted: false,
      canSetRule: true,
    );
    final harness = GroupRuleEditorScreenHarness();
    harness.server
      ..reply(booksPath, [books])
      ..reply(countsPath, [counts]);

    await withClock(noon, () async {
      await harness.pumpEditor(
        tester,
        cohort: cohort,
        offered: const [],
        questionsOn: true,
        features: const {CoreFeature.ruleVerses},
        rule: GroupRule.fromJson(const {
          'id': 'rule-1',
          'cohort_id': 'cohort-1',
          'cohort_name': 'فصل رابعة',
          'audiences': ['members'],
          'mode': 'add',
          'starts_on': '2027-01-10',
          'ends_on': '2027-02-01',
          'can_edit': true,
          'reaches': 28,
          'current': {'effective_date': '2027-01-10', 'weekdays': <Object>[]},
          'next': null,
        }),
      );
      await tester.tapKey(GroupRuleEditorViewKeys.addItem);
      await tester.tapKey(
        AddRuleItemSheetKeys.choiceFor(AddRuleItemChoice.verses),
      );
      await tester.tapKey(RuleVersesSheetKeys.wayFor(VersesWay.byDay));
      await tester.tapKey(DatedVersesFieldsKeys.add);
      await tester.tapKey(DatedPassageFieldsKeys.date);
    });

    final picker = tester.widget<DatePickerDialog>(
      find.byType(DatePickerDialog),
    );
    expect(picker.firstDate, DateTime(2027, 1, 10));
    expect(picker.lastDate, DateTime(2027, 2));
  });

  testWidgets('a class rule saves each date on its weekday', (tester) async {
    const cohort = CoreCohort(
      id: 'cohort-1',
      ref: 'cls:class-1',
      name: 'فصل رابعة',
      kind: CoreCohortKind.classCohort,
      deleted: false,
      canSetRule: true,
    );
    final harness = GroupRuleEditorScreenHarness();
    harness.server
      ..reply(booksPath, [books])
      ..reply(countsPath, [counts])
      ..reply('/v1/cohorts/cohort-1/rules', [
        const FakeCoreReply(200, {
          'id': 'rule-1',
          'cohort_id': 'cohort-1',
          'cohort_name': 'فصل رابعة',
          'audiences': ['members'],
          'mode': 'add',
          'starts_on': '2026-12-26',
          'ends_on': null,
          'can_edit': true,
          'reaches': 28,
          'current': {
            'effective_date': '2026-12-26',
            'weekdays': <Object>[],
          },
          'next': null,
        }),
      ]);

    await withClock(noon, () async {
      await harness.pumpEditor(
        tester,
        cohort: cohort,
        offered: const [],
        questionsOn: true,
        features: const {CoreFeature.ruleVerses},
      );
      await tester.tapKey(GroupRuleEditorViewKeys.addItem);
      await tester.tapKey(
        AddRuleItemSheetKeys.choiceFor(AddRuleItemChoice.verses),
      );
      await tester.tapKey(RuleVersesSheetKeys.wayFor(VersesWay.byDay));
      await addDay(tester, date: monday, from: '5', to: '9');
      await addDay(tester);
      await tester.tapKey(RuleVersesSheetKeys.submit);
      await tester.saveAndConfirm();
    });

    final body =
        harness.server.requestsTo('/v1/cohorts/cohort-1/rules').single.data
            as Json;
    final written = {
      for (final weekday in (body['weekdays'] as List<Object?>).cast<Json>())
        weekday['weekday']: [
          for (final item in (weekday['items'] as List<Object?>).cast<Json>())
            item['verses'],
        ],
    };
    expect(written, {
      0: [
        {
          'mode': 'by_day',
          'days': [
            {
              'date': '2026-12-27',
              'book': 'MAT',
              'chapter': 5,
              'from_verse': 1,
              'to_verse': 4,
            },
          ],
          'remind_at': null,
        },
      ],
      1: [
        {
          'mode': 'by_day',
          'days': [
            {
              'date': '2026-12-28',
              'book': 'MAT',
              'chapter': 5,
              'from_verse': 5,
              'to_verse': 9,
            },
          ],
          'remind_at': null,
        },
      ],
      for (final weekday in [2, 3, 4, 5, 6]) weekday: <Object?>[],
    });
  });
}
