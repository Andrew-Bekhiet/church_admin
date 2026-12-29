import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/core/widgets/confirmation_dialog.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_group_rules_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/dated_passage.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/new_rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_verses.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/verses_way.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/dated_passage_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/rule_verses_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/bible_book_picker.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/dated_passage_fields.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/dated_verses_fields.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/push_hour_field.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/split_verses_fields.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../utils.dart';
import '../../support/fake_core_server.dart';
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
}
