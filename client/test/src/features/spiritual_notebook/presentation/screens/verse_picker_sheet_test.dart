import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_group_rules_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_verse.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/verse_picker_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/bible_book_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../utils.dart';
import '../../support/fake_core_server.dart';
import '../../support/pump_spiritual_notebook.dart';
import '../../support/tap_key.dart';

void main() {
  const booksPath = '/v1/bible/books';
  const openSheet = ValueKey(#openSheet);
  const books = FakeCoreReply(200, {
    'items': [
      {'code': 'JHN', 'name': 'يوحنا', 'chapters': 21},
      {'code': 'JUD', 'name': 'يهوذا', 'chapters': 1},
    ],
  });

  late FakeCoreServer server;
  late List<AnswerVerse?> picked;

  setUp(() {
    picked = [];
    server = FakeCoreServer()..reply(booksPath, [books]);
    initGlobalProviderContainer([
      coreGroupRulesApiProvider.overrideWithValue(
        CoreGroupRulesApi(http: server.httpClient),
      ),
    ]);
  });

  tearDown(defaultTearDown);

  Future<void> open(WidgetTester tester) async {
    await SpiritualNotebookTestApp.pump(
      tester,
      Builder(
        builder: (context) => TextButton(
          key: openSheet,
          onPressed: () async =>
              picked.add(await VersePickerSheet.show(context)),
          child: const Text('آية'),
        ),
      ),
    );
    await tester.tapKey(openSheet);
  }

  Future<void> enter(
    WidgetTester tester, {
    required String chapter,
    required String verse,
  }) async {
    await tester.enterText(find.byKey(VersePickerSheetKeys.chapter), chapter);
    await tester.enterText(find.byKey(VersePickerSheetKeys.verse), verse);
    await tester.tapKey(VersePickerSheetKeys.done);
  }

  String? errorIn(WidgetTester tester) =>
      tester.widget<Text>(find.byKey(VersePickerSheetKeys.error)).data;

  testWidgets('hands back the verse, typed in either digits', (tester) async {
    await open(tester);
    await tester.tapKey(BibleBookPickerKeys.bookFor('JHN'));

    await enter(tester, chapter: '٣', verse: '16');

    expect(find.byType(VersePickerSheet), findsNothing);
    expect(picked, [
      const AnswerVerse(
        book: 'JHN',
        bookName: 'يوحنا',
        chapter: 3,
        verse: 16,
      ),
    ]);
  });

  testWidgets('says the range of each number that is outside it', (
    tester,
  ) async {
    await open(tester);
    await tester.tapKey(BibleBookPickerKeys.bookFor('JHN'));

    await enter(tester, chapter: '22', verse: '0');

    expect(
      errorIn(tester),
      'الأصحاح من ١ لـ ٢١\n'
      'الآية من ١ لـ ${AnswerVerse.maxVerse.inArabicDigits}',
    );
    expect(picked, isEmpty);
  });

  testWidgets('checks the chapter against the book it was changed to', (
    tester,
  ) async {
    await open(tester);
    await tester.tapKey(BibleBookPickerKeys.bookFor('JHN'));
    await tester.tapKey(VersePickerSheetKeys.changeBook);
    await tester.tapKey(BibleBookPickerKeys.bookFor('JUD'));

    await enter(tester, chapter: '3', verse: '5');

    expect(errorIn(tester), 'الأصحاح من ١ لـ ١');
    expect(picked, isEmpty);
  });

  testWidgets('asks for the books again after they did not come', (
    tester,
  ) async {
    server.reply(booksPath, [const FakeCoreReply.offline(), books]);
    await open(tester);

    expect(find.byKey(VersePickerSheetKeys.loadFailed), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byKey(VersePickerSheetKeys.loadFailed),
        matching: find.bySubtype<ButtonStyleButton>(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(BibleBookPickerKeys.bookFor('JHN')), findsOneWidget);
  });
}
