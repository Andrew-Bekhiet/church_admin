import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_text_input.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/bible_book.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/bible_testament.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/new_rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/reading_range_error.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/bible_book_picker.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/reading_chapters_form.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/reading_item_form.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../contrast_ratio.dart';
import '../../support/notebook_contrast.dart';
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
    ThemeData? theme,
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
      theme: theme,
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
    await tester.enterText(
      find.byKey(ReadingChaptersFormKeys.fromChapter),
      from,
    );
    await tester.enterText(find.byKey(ReadingChaptersFormKeys.toChapter), to);
    await tester.pump();
  }

  Future<void> submit(WidgetTester tester) async {
    await tester.ensureVisible(find.byKey(ReadingChaptersFormKeys.submit));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ReadingChaptersFormKeys.submit));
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

        expect(
          find.byKey(ReadingChaptersFormKeys.chaptersError),
          findsOneWidget,
        );
        expect(submitted, isEmpty);
      });
    }

    testWidgets('a range typed right after a wrong one clears the error', (
      tester,
    ) async {
      await pumpOnActs(tester);

      await type(tester, from: '9', to: '5');
      await type(tester, from: '2', to: '5');

      expect(find.byKey(ReadingChaptersFormKeys.chaptersError), findsNothing);
    });

    testWidgets('a wrong range leaves no chapters written above it', (
      tester,
    ) async {
      await pumpOnActs(tester);

      await type(tester, from: '9', to: '5');

      expect(find.byKey(ReadingChaptersFormKeys.chapters), findsNothing);
    });

    testWidgets('a screen reader hears why a range is refused', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpOnActs(tester);

      await type(tester, from: '1', to: '99');

      expect(
        tester.getSemantics(find.byKey(ReadingChaptersFormKeys.chaptersError)),
        isSemantics(
          label: 'أعمال الرسل فيه ٢٨ إصحاح: اكتب من ١ لـ ٢٨',
          isLiveRegion: true,
        ),
      );
      semantics.dispose();
    });

    for (final dark in [false, true]) {
      for (final (name, to) in [('ready', '5'), ('refused', '99')]) {
        testWidgets(
          'the add button reads (${dark ? 'dark' : 'light'}, $name)',
          (tester) async {
            await pumpOnActs(
              tester,
              theme: NotebookContrast.appTheme(dark: dark),
            );
            await type(tester, from: '1', to: to);
            await tester.pumpAndSettle();

            final label = find.descendant(
              of: find.byKey(ReadingChaptersFormKeys.submit),
              matching: find.byType(Text),
            );
            expect(
              NotebookContrast.textColorOf(
                tester,
                label,
              ).contrastAgainst(NotebookContrast.surfaceUnder(tester, label)),
              greaterThanOrEqualTo(ContrastRatio.readableTextRatio),
            );
          },
        );
      }
    }

    testWidgets('the chapters a day picked are the ones read', (tester) async {
      final submitted = await pumpOnActs(tester);

      await tester.tap(find.byKey(ReadingChaptersFormKeys.incrementPerDay));
      await tester.pump();
      await submit(tester);

      expect(submitted.map((reading) => reading.chaptersPerDay), [2]);
    });

    testWidgets('a book of one chapter has no slider', (tester) async {
      await pumpOnActs(tester, picked: jude);

      expect(find.byKey(ReadingChaptersFormKeys.chapterRange), findsNothing);
    });

    testWidgets('the slider moves on from the chapters typed', (tester) async {
      final submitted = await pumpOnActs(tester);
      await type(tester, from: '3', to: '12');

      final slider = find.byKey(ReadingChaptersFormKeys.chapterRange);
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
              find.byKey(ReadingChaptersFormKeys.toChapter),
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
