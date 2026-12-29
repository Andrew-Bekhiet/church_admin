import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/core/widgets/confirmation_dialog.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_group_rules_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/new_rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_verses.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/verses_way.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/rule_verses_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/bible_book_picker.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/core_status_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/notebook_choice_chip.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/push_hour_field.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/split_verses_fields.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/verse_split_preview.dart';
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
  final noon = Clock.fixed(DateTime.utc(2026, 12, 27, 10));
  const openSheet = ValueKey(#openSheet);
  const booksPath = '/v1/bible/books';
  const splitPath = '/v1/bible/split';
  const startsOn = CairoDay(year: 2026, month: 12, day: 27);
  const books = FakeCoreReply(200, {
    'items': [
      {'code': 'MAT', 'name': 'إنجيل متى', 'chapters': 28, 'testament': 'nt'},
    ],
  });
  const counted = FakeCoreReply(200, {
    'verse_count': 48,
    'last_day': '2027-01-06',
    'days': <Object>[],
  });

  late FakeCoreServer server;
  late List<NewVersesItem?> closedWith;

  setUpAll(() => initializeDateFormatting('ar_EG'));
  setUp(() {
    server = FakeCoreServer()
      ..reply(booksPath, [books])
      ..reply(splitPath, [counted]);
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
  }

  /// Picks the book and types the chapter and the pace.
  Future<void> fill(
    WidgetTester tester, {
    String chapter = '٥',
    String perDay = '4',
  }) async {
    await tester.tapKey(BibleBookPickerKeys.bookFor('MAT'));
    await tester.enterText(find.byKey(SplitVersesFieldsKeys.chapter), chapter);
    await tester.enterText(find.byKey(SplitVersesFieldsKeys.perDay), perDay);
    await tester.pump();
  }

  Future<void> pause(WidgetTester tester) async {
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
  }

  String? textOf(WidgetTester tester, Key key) =>
      tester.widget<Text>(find.byKey(key)).data;

  Future<void> submit(WidgetTester tester) =>
      tester.tapKey(RuleVersesSheetKeys.submit);

  testWidgets('offers «قسّم إصحاح» chosen, and no way it cannot do', (
    tester,
  ) async {
    await open(tester);

    expect(
      tester
          .widget<NotebookChoiceChip>(
            find.byKey(RuleVersesSheetKeys.wayFor(VersesWay.split)),
          )
          .isSelected,
      isTrue,
    );
  });

  testWidgets('says the verses and the last day after a pause', (tester) async {
    await withClock(noon, () async {
      await open(tester);
      await fill(tester);
      expect(find.byKey(VerseSplitPreviewKeys.asking), findsOneWidget);
      expect(server.requestsTo(splitPath), isEmpty);

      await pause(tester);
    });

    expect(
      textOf(tester, VerseSplitPreviewKeys.verseCount),
      'الإصحاح فيه ٤٨ آية',
    );
    expect(
      textOf(tester, VerseSplitPreviewKeys.lastDay),
      'هيخلص يوم ٦ يناير ٢٠٢٧',
    );
    expect(server.requestsTo(splitPath).single.uri.queryParameters, {
      'book': 'MAT',
      'chapter': '5',
      'per_day': '4',
      'start_date': '2026-12-27',
      'weekdays': '0,1,2,3,4,5,6',
    });
  });

  testWidgets('adds a split the rule ends before', (tester) async {
    await withClock(noon, () async {
      await open(
        tester,
        endsOn: const CairoDay(year: 2027, month: 1, day: 5),
      );
      await fill(tester);
      await pause(tester);
      await submit(tester);
    });

    expect(closedWith.single?.verses, isA<SplitVerses>());
  });

  for (final (day, words) in const [
    (5, 'القانون هيخلص يوم ٥ يناير ٢٠٢٧، قبل ما الإصحاح يخلص'),
    (6, 'هيخلص يوم ٦ يناير ٢٠٢٧'),
  ]) {
    testWidgets('of a rule ending on $day January says $words', (
      tester,
    ) async {
      await withClock(noon, () async {
        await open(tester, endsOn: CairoDay(year: 2027, month: 1, day: day));
        await fill(tester);
        await pause(tester);
      });

      expect(textOf(tester, VerseSplitPreviewKeys.lastDay), words);
    });
  }

  testWidgets('the chapter is spelled as the rest of the sheet spells it', (
    tester,
  ) async {
    await open(tester);
    await tester.tapKey(BibleBookPickerKeys.bookFor('MAT'));

    final field = tester.widget<TextField>(
      find.descendant(
        of: find.byKey(SplitVersesFieldsKeys.chapter),
        matching: find.byType(TextField),
      ),
    );

    expect(field.decoration?.labelText, 'الإصحاح');
  });

  testWidgets('asks nothing while the chapter is wrong, and says why', (
    tester,
  ) async {
    await open(tester);
    await fill(tester, chapter: '٢٩');
    await pause(tester);

    expect(server.requestsTo(splitPath), isEmpty);
    expect(
      textOf(tester, SplitVersesFieldsKeys.chapterError),
      'إنجيل متى: اكتب من ١ لـ ٢٨',
    );
  });

  testWidgets('a failure has a retry and does not block adding', (
    tester,
  ) async {
    server.reply(splitPath, [const FakeCoreReply.offline(), counted]);
    await open(tester);
    await fill(tester);
    await pause(tester);
    expect(
      textOf(tester, VerseSplitPreviewKeys.error),
      'مفيش اتصال بالإنترنت، جرّب تاني بعد شوية.',
    );

    await tester.tapKey(VerseSplitPreviewKeys.retry);
    expect(find.byKey(VerseSplitPreviewKeys.verseCount), findsOneWidget);
    await submit(tester);

    expect(closedWith.single?.verses, isA<SplitVerses>());
  });

  testWidgets('adds while the Core cannot be reached', (tester) async {
    server.reply(splitPath, [const FakeCoreReply.offline()]);
    await open(tester);
    await fill(tester);
    await pause(tester);

    await submit(tester);

    expect(closedWith, [
      const NewVersesItem(
        SplitVerses(
          book: 'MAT',
          bookName: 'إنجيل متى',
          chapter: 5,
          perDay: 4,
        ),
        chosenDays: {
          CoreWeekday.sunday,
          CoreWeekday.monday,
          CoreWeekday.tuesday,
          CoreWeekday.wednesday,
          CoreWeekday.thursday,
          CoreWeekday.friday,
          CoreWeekday.saturday,
        },
      ),
    ]);
  });

  testWidgets('a split the Core turns down is said in words', (tester) async {
    server.reply(splitPath, [FakeCoreReply.error(422, 'validation_failed')]);
    await open(tester);
    await fill(tester);
    await pause(tester);

    expect(
      textOf(tester, VerseSplitPreviewKeys.error),
      'مش هينفع تتقسم كده. غيّر الإصحاح أو عدد الآيات أو الأيام.',
    );
    expect(find.byKey(VerseSplitPreviewKeys.retry), findsNothing);
  });

  testWidgets('books that could not be read can be asked again', (
    tester,
  ) async {
    server.reply(booksPath, [const FakeCoreReply.offline(), books]);
    await open(tester);

    await tester.tapKey(CoreStatusViewKeys.action);

    expect(find.byKey(BibleBookPickerKeys.bookFor('MAT')), findsOneWidget);
  });

  testWidgets('a wrong field keeps the sheet open', (tester) async {
    await open(tester);
    await fill(tester, perDay: '٥١');
    await tester.pumpAndSettle();

    await submit(tester);

    expect(closedWith, isEmpty);
    expect(
      textOf(tester, SplitVersesFieldsKeys.perDayError),
      'اكتب من ١ لـ ٥٠',
    );
  });

  testWidgets('a second tap on add closes one sheet only', (tester) async {
    await open(tester);
    await fill(tester);
    await pause(tester);
    await tester.ensureVisible(find.byKey(RuleVersesSheetKeys.submit));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(RuleVersesSheetKeys.submit));
    await tester.tap(
      find.byKey(RuleVersesSheetKeys.submit),
      warnIfMissed: false,
    );
    await tester.pumpAndSettle();

    expect(closedWith, hasLength(1));
    expect(find.byKey(openSheet), findsOneWidget);
  });

  testWidgets('the message and the hour are added with it', (tester) async {
    await open(tester);
    await fill(tester);
    await pause(tester);
    await tester.enterText(
      find.byKey(SplitVersesFieldsKeys.message),
      'اقرأها بهدوء',
    );
    await tester.tapKey(PushHourFieldKeys.self);
    await tester.tapKey(PushHourFieldKeys.hourFor('07:00'));

    await submit(tester);

    final verses = closedWith.single?.verses;
    expect((verses! as SplitVerses).message, 'اقرأها بهدوء');
    expect((verses as SplitVerses).remindAt, '07:00');
  });

  testWidgets('his own split is not asked for a message', (tester) async {
    await open(tester, isOwn: true);
    await fill(tester);

    expect(find.byKey(SplitVersesFieldsKeys.message), findsNothing);
    expect(find.byKey(PushHourFieldKeys.self), findsOneWidget);
    await pause(tester);
  });

  testWidgets('leaving with something typed asks first', (tester) async {
    await open(tester);
    await fill(tester);
    await pause(tester);

    await tester.tapKey(RuleVersesSheetKeys.close);

    expect(find.byKey(ConfirmationDialogKeys.confirmButton), findsOneWidget);
    expect(closedWith, isEmpty);
  });

  testWidgets('leaving an untouched sheet closes it', (tester) async {
    await open(tester);

    await tester.tapKey(RuleVersesSheetKeys.close);

    expect(closedWith, [null]);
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
      await open(tester, theme: NotebookContrast.appTheme(dark: dark));
      await fill(tester);
      await pause(tester);
      final count = find.byKey(VerseSplitPreviewKeys.verseCount);
      await tester.ensureVisible(count);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(
        NotebookContrast.textColorOf(tester, count).contrastAgainst(
          NotebookContrast.surfaceUnder(tester, count),
        ),
        greaterThanOrEqualTo(4.5),
      );
      await submit(tester);
      expect(closedWith, hasLength(1));
    });
  }
}
