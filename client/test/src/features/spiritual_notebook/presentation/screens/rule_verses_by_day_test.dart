import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../contrast_ratio.dart';
import '../../../../utils.dart';
import '../../support/fake_core_server.dart';
import '../../support/group_rule_editor_screen_harness.dart';
import '../../support/notebook_contrast.dart';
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

  String? textOf(WidgetTester tester, Key key) =>
      tester.widget<Text>(find.byKey(key)).data;

  bool isEnabled(WidgetTester tester, Key key) =>
      tester.widget<ButtonStyleButton>(find.byKey(key)).onPressed != null;

  testWidgets('switching the chips keeps what was typed in each', (
    tester,
  ) async {
    await withClock(noon, () async {
      await open(tester);
      await addDay(tester);
      await tester.tapKey(RuleVersesSheetKeys.wayFor(VersesWay.split));
      await tester.tapKey(BibleBookPickerKeys.bookFor('MAT'));
      await type(tester, SplitVersesFieldsKeys.perDay, '7');
      await tester.tapKey(RuleVersesSheetKeys.wayFor(VersesWay.byDay));

      expect(
        textOf(tester, DatedVersesFieldsKeys.versesFor('2026-12-27')),
        'إنجيل متى ٥: ١ لـ ٤',
      );
      await tester.tapKey(RuleVersesSheetKeys.wayFor(VersesWay.split));
      expect(
        tester
            .widget<EditableText>(
              find.descendant(
                of: find.byKey(SplitVersesFieldsKeys.perDay),
                matching: find.byType(EditableText),
              ),
            )
            .controller
            .text,
        '7',
      );
    });
  });

  testWidgets('shows the dates in date order, each with its message', (
    tester,
  ) async {
    await withClock(noon, () async {
      await open(tester);
      await addDay(tester, date: monday, from: '5', to: '5');
      await tester.tapKey(DatedVersesFieldsKeys.add);
      await fillDay(tester);
      await type(tester, DatedPassageFieldsKeys.message, 'اقرأها بهدوء');
      await tester.tapKey(DatedPassageSheetKeys.submit);

      expect(
        textOf(tester, DatedVersesFieldsKeys.dateFor('2026-12-27')),
        'الأحد ٢٧ ديسمبر ٢٠٢٦',
      );
      expect(
        textOf(tester, DatedVersesFieldsKeys.messageFor('2026-12-27')),
        'اقرأها بهدوء',
      );
      expect(
        textOf(tester, DatedVersesFieldsKeys.versesFor('2026-12-28')),
        'إنجيل متى ٥: ٥',
      );
      expect(
        tester
            .getTopLeft(
              find.byKey(DatedVersesFieldsKeys.dateFor('2026-12-27')),
            )
            .dy,
        lessThan(
          tester
              .getTopLeft(
                find.byKey(DatedVersesFieldsKeys.dateFor('2026-12-28')),
              )
              .dy,
        ),
      );
    });
  });

  testWidgets('a date is edited, keeping its own date', (tester) async {
    await withClock(noon, () async {
      await open(tester);
      await addDay(tester);

      await tester.tapKey(DatedVersesFieldsKeys.rowFor('2026-12-27'));
      await type(tester, DatedPassageFieldsKeys.to, '9');
      await tester.tapKey(DatedPassageSheetKeys.submit);

      expect(
        textOf(tester, DatedVersesFieldsKeys.versesFor('2026-12-27')),
        'إنجيل متى ٥: ١ لـ ٩',
      );
    });
  });

  testWidgets('a date is removed', (tester) async {
    await withClock(noon, () async {
      await open(tester);
      await addDay(tester);
      await addDay(tester, date: monday);

      await tester.tapKey(DatedVersesFieldsKeys.removeFor('2026-12-27'));

      expect(
        find.byKey(DatedVersesFieldsKeys.rowFor('2026-12-27')),
        findsNothing,
      );
      expect(
        find.byKey(DatedVersesFieldsKeys.rowFor('2026-12-28')),
        findsOneWidget,
      );
    });
  });

  testWidgets('a date already chosen is refused', (tester) async {
    await withClock(noon, () async {
      await open(tester);
      await addDay(tester);

      await addDay(tester);

      expect(
        textOf(tester, DatedPassageFieldsKeys.dateError),
        'التاريخ ده متضاف قبل كده',
      );
    });
  });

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

  testWidgets('a date opened and left as it was closes without asking', (
    tester,
  ) async {
    await withClock(noon, () async {
      await open(tester);
      await addDay(tester);
      await tester.tapKey(DatedVersesFieldsKeys.rowFor('2026-12-27'));

      await tester.tapKey(DatedPassageSheetKeys.close);

      expect(find.byKey(DatedPassageSheetKeys.submit), findsNothing);
      expect(find.byKey(ConfirmationDialogKeys.confirmButton), findsNothing);
    });
  });

  final longMessage = 'اقرأها بهدوء ' * 14;

  void useSmallView(WidgetTester tester, Size size, double textScale) {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }

  void expectOnScreen(WidgetTester tester, Key key, Size size) {
    final rect = tester.getRect(find.byKey(key));

    expect(rect.top, greaterThanOrEqualTo(0));
    expect(rect.bottom, lessThanOrEqualTo(size.height));
  }

  testWidgets('a date left out is brought into view', (tester) async {
    const size = Size(360, 500);
    useSmallView(tester, size, 1);
    await withClock(noon, () async {
      await open(tester);
      await tester.tapKey(DatedVersesFieldsKeys.add);
      await tester.tapKey(BibleBookPickerKeys.bookFor('MAT'));
      await type(tester, DatedPassageFieldsKeys.chapter, '5');
      await type(tester, DatedPassageFieldsKeys.from, '1');
      await type(tester, DatedPassageFieldsKeys.to, '4');
      await type(tester, DatedPassageFieldsKeys.message, longMessage);

      await tester.tapKey(DatedPassageSheetKeys.submit);

      expectOnScreen(tester, DatedPassageFieldsKeys.dateError, size);
    });
  });

  testWidgets('a book left out is brought into view', (tester) async {
    const size = Size(320, 300);
    useSmallView(tester, size, 2);
    await withClock(noon, () async {
      await open(tester);
      await tester.tapKey(DatedVersesFieldsKeys.add);
      await chooseDate(tester, sunday);

      await tester.tapKey(DatedPassageSheetKeys.submit);

      expectOnScreen(tester, DatedPassageFieldsKeys.bookError, size);
    });
  });

  testWidgets('a chapter left out is brought into view', (tester) async {
    const size = Size(320, 480);
    useSmallView(tester, size, 2);
    await withClock(noon, () async {
      await open(tester);
      await tester.tapKey(DatedVersesFieldsKeys.add);
      await chooseDate(tester, sunday);
      await tester.tapKey(BibleBookPickerKeys.bookFor('MAT'));
      await type(tester, DatedPassageFieldsKeys.from, '1');
      await type(tester, DatedPassageFieldsKeys.to, '4');
      await type(tester, DatedPassageFieldsKeys.message, longMessage);

      await tester.tapKey(DatedPassageSheetKeys.submit);

      expectOnScreen(tester, DatedPassageFieldsKeys.chapterError, size);
    });
  });

  testWidgets('at 31 dates it says so and takes no more', (tester) async {
    final form = DatedVersesFormController();
    addTearDown(form.dispose);
    for (int day = 1; day <= 31; day++) {
      form.put(
        DatedPassage(
          date: '2027-01-${'$day'.padLeft(2, '0')}',
          book: 'MAT',
          chapter: 5,
          fromVerse: 1,
          toVerse: 4,
        ),
      );
    }

    await SpiritualNotebookTestApp.pump(
      tester,
      SingleChildScrollView(
        child: DatedVersesFields(
          form: form,
          window: const DatedVersesWindow(
            first: startsOn,
            last: CairoDay(year: 2099, month: 12, day: 31),
          ),
          onAdd: () {},
          onEdit: (_) {},
        ),
      ),
    );

    expect(textOf(tester, DatedVersesFieldsKeys.full), 'أقصى حاجة ٣١ يوم');
    expect(isEnabled(tester, DatedVersesFieldsKeys.add), isFalse);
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

  testWidgets('asks the Core for the verse numbers once', (tester) async {
    await withClock(noon, () async {
      await open(tester);
      expect(server.requestsTo(countsPath), isEmpty);

      await addDay(tester);
      await addDay(tester, date: monday);

      expect(server.requestsTo(countsPath), hasLength(1));
    });
  });

  testWidgets('waits for the verse numbers, and says they are on their way', (
    tester,
  ) async {
    final answer = Completer<FakeCoreReply>();
    server.reply(countsPath, [answer.future]);
    await withClock(noon, () async {
      await open(tester);
      await tester.ensureVisible(find.byKey(DatedVersesFieldsKeys.add));
      await tester.tap(find.byKey(DatedVersesFieldsKeys.add));
      await tester.pump(const Duration(seconds: 1));

      expect(find.byKey(DatedPassageSheetKeys.countsLoading), findsOneWidget);
      expect(isEnabled(tester, DatedPassageSheetKeys.submit), isFalse);
      answer.complete(counts);
      await tester.pumpAndSettle();
      expect(isEnabled(tester, DatedPassageSheetKeys.submit), isTrue);
    });
  });

  testWidgets('verse numbers that could not be read can be asked again', (
    tester,
  ) async {
    server.reply(countsPath, [const FakeCoreReply.offline(), counts]);
    await withClock(noon, () async {
      await open(tester);
      await tester.tapKey(DatedVersesFieldsKeys.add);
      expect(
        textOf(tester, DatedPassageSheetKeys.countsError),
        'مفيش اتصال بالإنترنت، جرّب تاني بعد شوية.',
      );

      await tester.tapKey(DatedPassageSheetKeys.countsRetry);
      await fillDay(tester, to: '49');
      await tester.tapKey(DatedPassageSheetKeys.submit);

      expect(
        textOf(tester, DatedPassageFieldsKeys.toError),
        'اكتب من ١ لـ ٤٨',
      );
    });
  });

  testWidgets('verse numbers that come after the sheet is closed are dropped', (
    tester,
  ) async {
    final answer = Completer<FakeCoreReply>();
    server.reply(countsPath, [answer.future]);
    await withClock(noon, () async {
      await open(tester);
      await tester.ensureVisible(find.byKey(DatedVersesFieldsKeys.add));
      await tester.tap(find.byKey(DatedVersesFieldsKeys.add));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(find.byKey(DatedPassageSheetKeys.close));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      answer.complete(counts);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byKey(DatedPassageSheetKeys.submit), findsNothing);
    });
  });

  testWidgets('a second tap on add a day opens one sheet', (tester) async {
    await withClock(noon, () async {
      await open(tester);
      await tester.ensureVisible(find.byKey(DatedVersesFieldsKeys.add));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(DatedVersesFieldsKeys.add));
      await tester.tap(
        find.byKey(DatedVersesFieldsKeys.add),
        warnIfMissed: false,
      );
      await tester.pumpAndSettle();

      expect(find.byKey(DatedPassageSheetKeys.submit), findsOneWidget);
    });
  });

  testWidgets('a second tap on «ضيف اليوم» adds one date', (tester) async {
    await withClock(noon, () async {
      await open(tester);
      await tester.tapKey(DatedVersesFieldsKeys.add);
      await fillDay(tester);
      await tester.ensureVisible(find.byKey(DatedPassageSheetKeys.submit));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(DatedPassageSheetKeys.submit));
      await tester.tap(
        find.byKey(DatedPassageSheetKeys.submit),
        warnIfMissed: false,
      );
      await tester.pumpAndSettle();

      expect(find.byKey(RuleVersesSheetKeys.submit), findsOneWidget);
      expect(
        find.byKey(DatedVersesFieldsKeys.rowFor('2026-12-27')),
        findsOneWidget,
      );
    });
  });

  testWidgets('an empty list is not added, and says why', (tester) async {
    await withClock(noon, () async {
      await open(tester);

      await tester.tapKey(RuleVersesSheetKeys.submit);

      expect(closedWith, isEmpty);
      expect(
        textOf(tester, DatedVersesFieldsKeys.error),
        'ضيف يوم واحد على الأقل',
      );
    });
  });

  testWidgets('adds the dates with the hour of the push', (tester) async {
    await withClock(noon, () async {
      await open(tester);
      await addDay(tester);
      await tester.tapKey(PushHourFieldKeys.self);
      await tester.tapKey(PushHourFieldKeys.hourFor('07:00'));

      await tester.tapKey(RuleVersesSheetKeys.submit);

      expect(closedWith, [
        const NewVersesItem(
          DatedVerses(
            days: [
              DatedPassage(
                date: '2026-12-27',
                book: 'MAT',
                bookName: 'إنجيل متى',
                chapter: 5,
                fromVerse: 1,
                toVerse: 4,
              ),
            ],
            remindAt: '07:00',
          ),
          chosenDays: {CoreWeekday.sunday},
        ),
      ]);
    });
  });

  testWidgets('his own dates are not asked for a message', (tester) async {
    await withClock(noon, () async {
      await open(tester, isOwn: true);
      await tester.tapKey(DatedVersesFieldsKeys.add);
      await tester.tapKey(BibleBookPickerKeys.bookFor('MAT'));

      expect(find.byKey(DatedPassageFieldsKeys.chapter), findsOneWidget);
      expect(find.byKey(DatedPassageFieldsKeys.message), findsNothing);
    });
  });

  testWidgets('leaving a day with something typed asks first', (tester) async {
    await withClock(noon, () async {
      await open(tester);
      await tester.tapKey(DatedVersesFieldsKeys.add);
      await tester.tapKey(BibleBookPickerKeys.bookFor('MAT'));

      await tester.tapKey(DatedPassageSheetKeys.close);

      expect(find.byKey(ConfirmationDialogKeys.confirmButton), findsOneWidget);
    });
  });

  testWidgets('leaving with dates chosen asks first', (tester) async {
    await withClock(noon, () async {
      await open(tester);
      await addDay(tester);

      await tester.tapKey(RuleVersesSheetKeys.close);

      expect(find.byKey(ConfirmationDialogKeys.confirmButton), findsOneWidget);
      expect(closedWith, isEmpty);
    });
  });

  for (final dark in [false, true]) {
    testWidgets('holds at 320 dp with large text, '
        '${dark ? 'dark' : 'light'}', (tester) async {
      tester.view
        ..physicalSize = const Size(320, 640)
        ..devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await withClock(noon, () async {
        await open(tester, theme: NotebookContrast.appTheme(dark: dark));
        await addDay(tester);
        final verses = find.byKey(
          DatedVersesFieldsKeys.versesFor('2026-12-27'),
        );
        await tester.ensureVisible(verses);
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(
          NotebookContrast.textColorOf(tester, verses).contrastAgainst(
            NotebookContrast.surfaceUnder(tester, verses),
          ),
          greaterThanOrEqualTo(4.5),
        );
        await tester.tapKey(RuleVersesSheetKeys.submit);
        expect(closedWith, hasLength(1));
      });
    });
  }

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
