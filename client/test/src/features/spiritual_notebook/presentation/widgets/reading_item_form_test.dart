import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_spiritual_notebook.dart';

void main() {
  const acts = BibleBook(
    code: 'ACT',
    name: 'أعمال الرسل',
    chapters: 28,
    testament: BibleTestament.newTestament,
  );

  const jude = BibleBook(
    code: 'JUD',
    name: 'يهوذا',
    chapters: 1,
    testament: BibleTestament.newTestament,
  );

  Future<List<NewReadingItem>> pumpOnActs(
    WidgetTester tester, {
    BibleBook picked = acts,
  }) async {
    final submitted = <NewReadingItem>[];
    await SpiritualNotebookTestApp.pump(
      tester,
      SingleChildScrollView(
        child: ReadingItemForm(
          books: const [acts, jude],
          booksFailed: false,
          onRetryBooks: () {},
          onSubmit: submitted.add,
        ),
      ),
    );
    await tester.tap(find.byKey(BibleBookPickerKeys.bookFor(picked.code)));
    await tester.pumpAndSettle();

    return submitted;
  }

  Future<void> type(
    WidgetTester tester, {
    required String from,
    required String to,
  }) async {
    await tester.enterText(find.byKey(ReadingItemFormKeys.fromChapter), from);
    await tester.enterText(find.byKey(ReadingItemFormKeys.toChapter), to);
    await tester.pump();
  }

  Future<void> submit(WidgetTester tester) async {
    await tester.ensureVisible(find.byKey(ReadingItemFormKeys.submit));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ReadingItemFormKeys.submit));
    await tester.pump();
  }

  group('ReadingItemForm', () {
    testWidgets('chapters typed are the chapters read', (tester) async {
      final submitted = await pumpOnActs(tester);

      await type(tester, from: '٣', to: '12');
      await submit(tester);

      expect(submitted, const [
        NewReadingItem(
          book: acts,
          fromChapter: 3,
          toChapter: 12,
          chaptersPerDay: 1,
        ),
      ]);
    });

    for (final (from, to) in [('0', '5'), ('9', '5'), ('1', '29'), ('', '5')]) {
      testWidgets('from «$from» to «$to» is refused beside the fields', (
        tester,
      ) async {
        final submitted = await pumpOnActs(tester);

        await type(tester, from: from, to: to);
        await submit(tester);

        expect(find.byKey(ReadingItemFormKeys.chaptersError), findsOneWidget);
        expect(submitted, isEmpty);
      });
    }

    testWidgets('a range typed right after a wrong one clears the error', (
      tester,
    ) async {
      await pumpOnActs(tester);

      await type(tester, from: '9', to: '5');
      await type(tester, from: '2', to: '5');

      expect(find.byKey(ReadingItemFormKeys.chaptersError), findsNothing);
    });

    testWidgets('a wrong range leaves no chapters written above it', (
      tester,
    ) async {
      await pumpOnActs(tester);

      await type(tester, from: '9', to: '5');

      expect(
        tester.widget<Text>(find.byKey(ReadingItemFormKeys.chapters)).data,
        isEmpty,
      );
    });

    testWidgets('the chapters a day picked are the ones read', (tester) async {
      final submitted = await pumpOnActs(tester);

      await tester.tap(find.byKey(ReadingItemFormKeys.incrementPerDay));
      await tester.pump();
      await submit(tester);

      expect(submitted.map((reading) => reading.chaptersPerDay), [2]);
    });

    testWidgets('a book of one chapter has no slider', (tester) async {
      await pumpOnActs(tester, picked: jude);

      expect(find.byKey(ReadingItemFormKeys.chapterRange), findsNothing);
    });

    testWidgets('the slider moves on from the chapters typed', (tester) async {
      final submitted = await pumpOnActs(tester);
      await type(tester, from: '3', to: '12');

      final slider = find.byKey(ReadingItemFormKeys.chapterRange);
      await tester.tapAt(
        tester.getRect(slider).centerLeft + const Offset(4, 0),
      );
      await tester.pumpAndSettle();
      await submit(tester);

      expect(submitted, const [
        NewReadingItem(
          book: acts,
          fromChapter: 3,
          toChapter: 28,
          chaptersPerDay: 1,
        ),
      ]);
      expect(
        tester
            .widget<AdvancedTextInput<ReadingRangeError>>(
              find.byKey(ReadingItemFormKeys.toChapter),
            )
            .field
            .fieldValue,
        '٢٨',
      );
    });

    testWidgets('a narrow phone with large text reaches the add button', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(320, 640)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final submitted = await pumpOnActs(tester);

      await submit(tester);

      expect(submitted, hasLength(1));
    });
  });
}
