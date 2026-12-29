import 'dart:async';

import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_group_rules_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/new_rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/verses_way.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/dated_passage_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/rule_verses_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/bible_book_picker.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/dated_passage_fields.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/dated_verses_fields.dart';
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

  bool isEnabled(WidgetTester tester, Key key) =>
      tester.widget<ButtonStyleButton>(find.byKey(key)).onPressed != null;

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
}
