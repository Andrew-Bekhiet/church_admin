import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/add_rule_item_choice.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/add_rule_item_result.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/bible_book.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/bible_testament.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/new_rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/reading_spec.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/add_rule_item_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/bible_book_picker.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/custom_item_form.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/reading_chapters_form.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/reading_item_form.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_spiritual_notebook.dart';

/// «+ بند»: the choices that apply, and the item each one closes the sheet
/// with.
void main() {
  const openSheet = ValueKey(#openSheet);
  const metanoia = RuleItem(
    key: 'metanoia',
    type: CoreItemType.count,
    target: 10,
    core: false,
  );
  const acts = BibleBook(
    code: 'ACT',
    name: 'أعمال الرسل',
    chapters: 28,
    testament: BibleTestament.newTestament,
  );
  const genesis = BibleBook(
    code: 'GEN',
    name: 'التكوين',
    chapters: 50,
    testament: BibleTestament.oldTestament,
  );

  late List<AddRuleItemResult?> closedWith;
  late int bookLoads;

  Future<void> openWith(
    WidgetTester tester, {
    List<RuleItem> programItems = const [metanoia],
    List<BibleBook>? books = const [acts, genesis],
    bool booksFailed = false,
  }) async {
    await SpiritualNotebookTestApp.pump(
      tester,
      Builder(
        builder: (context) => TextButton(
          key: openSheet,
          onPressed: () async => closedWith.add(
            await showModalBottomSheet<AddRuleItemResult>(
              context: context,
              isScrollControlled: true,
              builder: (_) => AddRuleItemSheet(
                programItems: programItems,
                books: books,
                booksFailed: booksFailed,
                onLoadBooks: () => bookLoads++,
              ),
            ),
          ),
          child: const Text('+'),
        ),
      ),
    );
    await tester.tap(find.byKey(openSheet));
    await tester.pumpAndSettle();
  }

  Future<void> tapKey(WidgetTester tester, Key key) async {
    await tester.ensureVisible(find.byKey(key));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(key));
    await tester.pumpAndSettle();
  }

  Future<void> choose(WidgetTester tester, AddRuleItemChoice choice) =>
      tapKey(tester, AddRuleItemSheetKeys.choiceFor(choice));

  setUp(() {
    closedWith = [];
    bookLoads = 0;
  });

  testWidgets('offers the three kinds of item', (tester) async {
    await openWith(tester);

    expect(
      [
        for (final choice in AddRuleItemChoice.values)
          if (choice != AddRuleItemChoice.question &&
              choice != AddRuleItemChoice.verses)
            find.byKey(AddRuleItemSheetKeys.choiceFor(choice)),
      ],
      everyElement(findsOneWidget),
    );
    // Offered only where questions are written.
    expect(
      find.byKey(
        AddRuleItemSheetKeys.choiceFor(AddRuleItemChoice.question),
      ),
      findsNothing,
    );
    expect(
      find.byKey(
        AddRuleItemSheetKeys.choiceFor(AddRuleItemChoice.verses),
      ),
      findsNothing,
    );
  });

  testWidgets('with every program item listed, «بند من القانون» is not '
      'offered', (tester) async {
    await openWith(tester, programItems: const []);

    expect(
      find.byKey(AddRuleItemSheetKeys.choiceFor(AddRuleItemChoice.program)),
      findsNothing,
    );
  });

  testWidgets('«بند من القانون» closes with the program item tapped', (
    tester,
  ) async {
    await openWith(tester);
    await choose(tester, AddRuleItemChoice.program);
    await tapKey(tester, AddRuleItemSheetKeys.programItemFor(metanoia.key));

    expect(closedWith, [const AddNewItem(NewProgramItem(metanoia))]);
  });

  testWidgets('«بند حر» with no title says so and stays open', (
    tester,
  ) async {
    await openWith(tester);
    await choose(tester, AddRuleItemChoice.custom);
    await tapKey(tester, CustomItemFormKeys.submit);

    expect(
      tester
          .widget<TextField>(find.byKey(CustomItemFormKeys.title))
          .decoration
          ?.errorText,
      isNotNull,
    );
    expect(closedWith, isEmpty);
  });

  testWidgets('«بند حر» counted to 3 closes with its title and target', (
    tester,
  ) async {
    await openWith(tester);
    await choose(tester, AddRuleItemChoice.custom);
    await tester.enterText(find.byKey(CustomItemFormKeys.title), 'زيارة');
    await tapKey(tester, CustomItemFormKeys.typeFor(CoreItemType.count));
    await tapKey(tester, CustomItemFormKeys.incrementTarget);
    await tapKey(tester, CustomItemFormKeys.incrementTarget);
    await tapKey(tester, CustomItemFormKeys.submit);

    expect(closedWith, [
      const AddNewItem(
        NewCustomItem(title: 'زيارة', type: CoreItemType.count, target: 3),
      ),
    ]);
  });

  testWidgets('«قراية من الكتاب» asks for the books', (tester) async {
    await openWith(tester, books: null);
    // The books are still on their way: the spinner never settles.
    await tester.tap(
      find.byKey(AddRuleItemSheetKeys.choiceFor(AddRuleItemChoice.reading)),
    );
    await tester.pump();

    expect(bookLoads, 1);
    expect(find.byKey(ReadingItemFormKeys.loadingBooks), findsOneWidget);
  });

  testWidgets('books that could not be read can be asked for again', (
    tester,
  ) async {
    await openWith(tester, books: null, booksFailed: true);
    await choose(tester, AddRuleItemChoice.reading);
    await tapKey(tester, ReadingItemFormKeys.retryBooks);

    expect(bookLoads, 2);
  });

  testWidgets('the book search ignores the hamza', (tester) async {
    await openWith(tester);
    await choose(tester, AddRuleItemChoice.reading);
    await tester.enterText(find.byKey(BibleBookPickerKeys.search), 'اعمال');
    await tester.pumpAndSettle();

    expect(find.byKey(BibleBookPickerKeys.bookFor(acts.code)), findsOneWidget);
    expect(find.byKey(BibleBookPickerKeys.bookFor(genesis.code)), findsNothing);
  });

  testWidgets('a reading covers the whole book, a chapter a day, by default', (
    tester,
  ) async {
    await openWith(tester);
    await choose(tester, AddRuleItemChoice.reading);
    await tapKey(tester, BibleBookPickerKeys.bookFor(acts.code));
    await tapKey(tester, ReadingChaptersFormKeys.submit);

    expect(closedWith, [
      const AddNewItem(
        NewReadingItem(
          book: acts,
          fromChapter: 1,
          toChapter: 28,
          chaptersPerDay: 1,
        ),
      ),
    ]);
  });

  testWidgets("the chapters end at the book's last chapter", (tester) async {
    await openWith(tester);
    await choose(tester, AddRuleItemChoice.reading);
    await tapKey(tester, BibleBookPickerKeys.bookFor(acts.code));

    expect(
      tester
          .widget<RangeSlider>(find.byKey(ReadingChaptersFormKeys.chapterRange))
          .max,
      acts.chapters,
    );
  });

  testWidgets('a reading asks at most 10 chapters a day', (tester) async {
    await openWith(tester);
    await choose(tester, AddRuleItemChoice.reading);
    await tapKey(tester, BibleBookPickerKeys.bookFor(acts.code));
    for (int tap = 0; tap < 12; tap++) {
      await tapKey(tester, ReadingChaptersFormKeys.incrementPerDay);
    }

    expect(
      tester.widget<Text>(find.byKey(ReadingChaptersFormKeys.perDay)).data,
      ReadingSpec.maxChaptersPerDay.inArabicDigits,
    );
  });
}
