import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/dated_verses_form_controller.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_group_rules_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/dated_passage.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/dated_verses_window.dart';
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

import '../../../../contrast_ratio.dart';
import '../../../../utils.dart';
import '../../support/fake_core_server.dart';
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
}
