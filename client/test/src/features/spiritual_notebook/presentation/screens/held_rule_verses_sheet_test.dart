import 'dart:async';

import 'package:church_admin/church_admin.dart';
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
  const splitPath = '/v1/bible/split';
  const countsPath = '/v1/bible/verse-counts';
  final noon = Clock.fixed(DateTime.utc(2026, 12, 26, 10));
  const startsOn = CairoDay(year: 2026, month: 12, day: 26);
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
  const counted = FakeCoreReply(200, {
    'verse_count': 48,
    'last_day': '2027-01-06',
    'days': [
      {'date': '2026-12-13', 'from_verse': 1, 'to_verse': 4},
      {'date': '2026-12-16', 'from_verse': 5, 'to_verse': 8},
    ],
  });
  const split = SplitVerses(
    book: 'MAT',
    bookName: 'إنجيل متى',
    chapter: 5,
    perDay: 4,
    startDate: '2026-12-13',
    message: 'اقرأها بهدوء',
    remindAt: '07:00',
  );
  const dated = DatedVerses(
    days: [
      DatedPassage(
        date: '2026-12-20',
        book: 'MAT',
        bookName: 'إنجيل متى',
        chapter: 5,
        fromVerse: 1,
        toVerse: 2,
        message: 'أول يوم',
      ),
      DatedPassage(
        date: '2026-12-30',
        book: 'MAT',
        bookName: 'إنجيل متى',
        chapter: 5,
        fromVerse: 3,
        toVerse: 3,
      ),
    ],
  );

  late FakeCoreServer server;
  late List<RuleItemEdit?> closedWith;

  setUpAll(() => initializeDateFormatting('ar_EG'));
  setUp(() {
    server = FakeCoreServer()
      ..reply(booksPath, [books])
      ..reply(splitPath, [counted])
      ..reply(countsPath, [counts]);
    closedWith = [];
    initGlobalProviderContainer([
      coreGroupRulesApiProvider.overrideWithValue(
        CoreGroupRulesApi(http: server.httpClient),
      ),
    ]);
  });
  tearDown(defaultTearDown);

  RuleItemByDay held(RuleVerses verses) {
    return RuleItemByDay({
      for (final day in const [CoreWeekday.sunday, CoreWeekday.wednesday])
        day: RuleItem(
          key: 'v_0a0b0c0d',
          type: CoreItemType.check,
          target: 1,
          core: false,
          title: 'آيات',
          verses: verses.onWeekday(day),
        ),
    });
  }

  Future<void> settle(WidgetTester tester) async {
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
  }

  Future<void> open(
    WidgetTester tester,
    RuleVerses verses, {
    RuleEntry? entry,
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
            await RuleVersesSheet.show(
              context,
              entry: entry ?? HeldRuleEntry(held(verses)),
              saved: held(verses),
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
    await settle(tester);
  }

  Future<void> type(WidgetTester tester, Key key, String text) async {
    await tester.ensureVisible(find.byKey(key));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(key), text);
    await settle(tester);
  }

  String? textOf(WidgetTester tester, Key key) =>
      tester.widget<Text>(find.byKey(key)).data;

  String typedIn(WidgetTester tester, Key key) => tester
      .widget<EditableText>(
        find.descendant(
          of: find.byKey(key),
          matching: find.byType(EditableText),
        ),
      )
      .controller
      .text;

  void narrow(WidgetTester tester) {
    tester.view
      ..physicalSize = const Size(320, 640)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }

  Future<void> expectReadable(WidgetTester tester, Key key) async {
    final text = find.byKey(key);
    await tester.ensureVisible(text);
    await tester.pumpAndSettle();

    expect(
      NotebookContrast.textColorOf(
        tester,
        text,
      ).contrastAgainst(NotebookContrast.surfaceUnder(tester, text)),
      greaterThanOrEqualTo(4.5),
    );
  }

  group('a held split', () {
    testWidgets('opens filled, with its first day, and «تمام» gives it back', (
      tester,
    ) async {
      await withClock(noon, () async {
        await open(tester, split);

        expect(typedIn(tester, SplitVersesFieldsKeys.chapter), '٥');
        expect(typedIn(tester, SplitVersesFieldsKeys.perDay), '٤');
        expect(
          typedIn(tester, SplitVersesFieldsKeys.message),
          'اقرأها بهدوء',
        );
        expect(
          textOf(tester, VersesDayPreviewKeys.title),
          'هيظهر للمخدوم كده',
        );
        expect(
          textOf(tester, VersesDayPreviewKeys.verses),
          'إنجيل متى ٥: ١ لـ ٤',
        );
        expect(textOf(tester, VersesDayPreviewKeys.message), 'اقرأها بهدوء');
        expect(find.byKey(RuleVersesSheetKeys.recounted), findsNothing);

        await tester.tapKey(RuleVersesSheetKeys.submit);
      });

      final edit = closedWith.single as SetRuleVerses?;
      expect(edit?.days, {CoreWeekday.sunday, CoreWeekday.wednesday});
      expect(edit?.verses.writesSameAs(split), isTrue);
      expect(
        server.requestsTo(splitPath).single.uri.queryParameters['start_date'],
        '2026-12-13',
      );
    });

    testWidgets('says it is counted again once the number differs', (
      tester,
    ) async {
      await withClock(noon, () async {
        await open(tester, split);

        await type(tester, SplitVersesFieldsKeys.perDay, '6');

        expect(
          textOf(tester, RuleVersesSheetKeys.recounted),
          'الآيات هتتعد من تاني من يوم ١٣ ديسمبر بالعدد والأيام دول.',
        );
      });
    });

    testWidgets('shows no first day while the Core has not answered', (
      tester,
    ) async {
      final answer = Completer<FakeCoreReply>();
      server.reply(splitPath, [answer.future]);
      await withClock(noon, () async {
        await SpiritualNotebookTestApp.pump(
          tester,
          Builder(
            builder: (context) => TextButton(
              key: openSheet,
              onPressed: () async => closedWith.add(
                await RuleVersesSheet.show(
                  context,
                  entry: HeldRuleEntry(held(split)),
                  startsOn: startsOn,
                ),
              ),
              child: const Text('+'),
            ),
          ),
        );
        await tester.ensureVisible(find.byKey(openSheet));
        await tester.tap(find.byKey(openSheet));
        await tester.pump(const Duration(milliseconds: 600));
        await tester.pump(const Duration(milliseconds: 600));

        expect(find.byKey(VerseSplitPreviewKeys.asking), findsOneWidget);
        expect(find.byKey(VersesDayPreviewKeys.verses), findsNothing);

        answer.complete(counted);
        await tester.pumpAndSettle();

        expect(find.byKey(VersesDayPreviewKeys.verses), findsOneWidget);
      });
    });

    testWidgets('shows no first day when the Core refuses the split', (
      tester,
    ) async {
      server.reply(splitPath, [FakeCoreReply.error(422, 'validation_failed')]);
      await withClock(noon, () => open(tester, split));

      expect(find.byKey(VersesDayPreviewKeys.verses), findsNothing);
    });

    testWidgets('of his own says it shows to him, with no message', (
      tester,
    ) async {
      await withClock(
        noon,
        () => open(tester, split.copyWith(message: null), isOwn: true),
      );

      expect(textOf(tester, VersesDayPreviewKeys.title), 'هيظهر لك كده');
      expect(find.byKey(VersesDayPreviewKeys.message), findsNothing);
    });

    testWidgets('with an hour this version does not offer still opens', (
      tester,
    ) async {
      await withClock(
        noon,
        () => open(tester, split.copyWith(remindAt: '07:30')),
      );

      expect(tester.takeException(), isNull);
      await tester.tapKey(RuleVersesSheetKeys.submit);
      final edit = closedWith.single as SetRuleVerses?;
      expect((edit?.verses as SplitVerses?)?.remindAt, '07:30');
    });

    testWidgets('«شيل البند» removes it', (tester) async {
      await withClock(noon, () async {
        await open(tester, split);

        await tester.tapKey(RuleVersesSheetKeys.remove);
      });

      expect(closedWith, [RemoveRuleItem(held(split).whole)]);
    });

    testWidgets('one taken out of the rule has nothing to remove', (
      tester,
    ) async {
      await withClock(
        noon,
        () => open(tester, split, entry: RemovedRuleEntry(held(split))),
      );

      expect(find.byKey(RuleVersesSheetKeys.remove), findsNothing);
      expect(typedIn(tester, SplitVersesFieldsKeys.perDay), '٤');
    });

    testWidgets('books that fail leave «شيل البند», and a retry fills the '
        'form', (tester) async {
      server.reply(booksPath, [const FakeCoreReply.offline(), books]);
      await withClock(noon, () async {
        await open(tester, split);

        expect(find.byKey(RuleVersesSheetKeys.remove), findsOneWidget);
        expect(find.byKey(SplitVersesFieldsKeys.perDay), findsNothing);

        await tester.tapKey(CoreStatusViewKeys.action);
        await settle(tester);

        expect(typedIn(tester, SplitVersesFieldsKeys.perDay), '٤');
      });
    });

    testWidgets('books that arrive after it is closed change nothing', (
      tester,
    ) async {
      final answer = Completer<FakeCoreReply>();
      server.reply(booksPath, [answer.future]);
      await withClock(noon, () async {
        await SpiritualNotebookTestApp.pump(
          tester,
          Builder(
            builder: (context) => TextButton(
              key: openSheet,
              onPressed: () async => closedWith.add(
                await RuleVersesSheet.show(
                  context,
                  entry: HeldRuleEntry(held(split)),
                  startsOn: startsOn,
                ),
              ),
              child: const Text('+'),
            ),
          ),
        );
        await tester.tap(find.byKey(openSheet));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));
        await tester.tap(find.byKey(RuleVersesSheetKeys.close));
        await tester.pumpAndSettle();

        answer.complete(books);
        await tester.pumpAndSettle();
      });

      expect(tester.takeException(), isNull);
      expect(closedWith, [null]);
    });
  });

  group('held dates', () {
    testWidgets('open on «أحدد كل يوم» with every date, and «تمام» gives them '
        'back', (tester) async {
      await withClock(noon, () async {
        await open(tester, dated);

        expect(
          textOf(tester, DatedVersesFieldsKeys.versesFor('2026-12-20')),
          'إنجيل متى ٥: ١ لـ ٢',
        );
        expect(
          textOf(tester, DatedVersesFieldsKeys.versesFor('2026-12-30')),
          'إنجيل متى ٥: ٣',
        );
        expect(
          textOf(tester, VersesDayPreviewKeys.verses),
          'إنجيل متى ٥: ١ لـ ٢',
        );
        expect(textOf(tester, VersesDayPreviewKeys.message), 'أول يوم');

        await tester.tapKey(RuleVersesSheetKeys.submit);
      });

      final edit = closedWith.single as SetRuleVerses?;
      expect(edit?.verses.writesSameAs(dated), isTrue);
      expect(edit?.days, {CoreWeekday.sunday, CoreWeekday.wednesday});
    });

    testWidgets('a past date keeps its date when its verses are changed, with '
        'its book already picked', (tester) async {
      await withClock(noon, () async {
        await open(tester, dated);
        await tester.tapKey(DatedVersesFieldsKeys.rowFor('2026-12-20'));

        await type(tester, DatedPassageFieldsKeys.to, '9');
        await tester.tapKey(DatedPassageSheetKeys.submit);

        expect(
          textOf(tester, DatedVersesFieldsKeys.versesFor('2026-12-20')),
          'إنجيل متى ٥: ١ لـ ٩',
        );
        expect(
          textOf(tester, VersesDayPreviewKeys.verses),
          'إنجيل متى ٥: ١ لـ ٩',
        );
      });
    });

    testWidgets('of a rule that has ended open no calendar', (tester) async {
      await withClock(noon, () async {
        await open(
          tester,
          dated,
          endsOn: const CairoDay(year: 2026, month: 12, day: 24),
        );
        await tester.tapKey(DatedVersesFieldsKeys.rowFor('2026-12-20'));

        await tester.tapKey(DatedPassageFieldsKeys.date);

        expect(find.byType(DatePickerDialog), findsNothing);
        expect(tester.takeException(), isNull);
      });
    });
  });

  for (final dark in [false, true]) {
    testWidgets('holds at 320 dp with large text, '
        '${dark ? 'dark' : 'light'}', (tester) async {
      narrow(tester);
      await withClock(noon, () async {
        await open(tester, split, theme: NotebookContrast.appTheme(dark: dark));
        await type(tester, SplitVersesFieldsKeys.perDay, '6');

        for (final key in [
          RuleVersesSheetKeys.recounted,
          VersesDayPreviewKeys.verses,
          VersesDayPreviewKeys.message,
        ]) {
          await expectReadable(tester, key);
        }
        await tester.ensureVisible(find.byKey(RuleVersesSheetKeys.remove));
        await tester.pumpAndSettle();
      });

      expect(tester.takeException(), isNull);
    });

    testWidgets('the sheet by day holds at 320 dp with large text, '
        '${dark ? 'dark' : 'light'}', (tester) async {
      narrow(tester);
      await withClock(noon, () async {
        await open(tester, dated, theme: NotebookContrast.appTheme(dark: dark));

        for (final key in [
          VersesDayPreviewKeys.verses,
          VersesDayPreviewKeys.message,
        ]) {
          await expectReadable(tester, key);
        }
        await tester.ensureVisible(find.byKey(RuleVersesSheetKeys.remove));
        await tester.pumpAndSettle();
      });

      expect(tester.takeException(), isNull);
    });

    testWidgets('the sheet with books not read holds at 320 dp with large '
        'text, ${dark ? 'dark' : 'light'}', (tester) async {
      server.reply(booksPath, [const FakeCoreReply.offline()]);
      narrow(tester);
      await withClock(noon, () async {
        await open(tester, split, theme: NotebookContrast.appTheme(dark: dark));

        expect(find.byKey(CoreStatusViewKeys.action), findsOneWidget);
        await tester.ensureVisible(find.byKey(RuleVersesSheetKeys.remove));
        await tester.pumpAndSettle();
      });

      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a held hour that is not offered is written as the others are', (
    tester,
  ) async {
    await withClock(noon, () async {
      await open(tester, const DatedVerses(days: [], remindAt: '07:30'));
    });

    final shown = tester.widget<Text>(
      find.descendant(
        of: find.byKey(PushHourFieldKeys.hourFor('07:30')),
        matching: find.byType(Text),
      ),
    );
    expect(shown.data, '٧:٣٠ ص');
  });
}
