import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// «قراية من الكتاب»: a book picked from [books], from one of its chapters
/// to another, and how many chapters a day (1 to 10).
class ReadingItemForm extends StatefulWidget {
  /// The books, once read; none while they load or when they failed.
  final List<BibleBook>? books;
  final bool booksFailed;
  final VoidCallback onRetryBooks;
  final ValueChanged<NewReadingItem> onSubmit;

  const ReadingItemForm({
    required this.books,
    required this.booksFailed,
    required this.onRetryBooks,
    required this.onSubmit,
    super.key,
  });

  @override
  State<ReadingItemForm> createState() => _ReadingItemFormState();
}

class _ReadingItemFormState extends State<ReadingItemForm> {
  BibleBook? _book;
  RangeValues _chapters = const RangeValues(1, 1);
  int _perDay = 1;

  @override
  Widget build(BuildContext context) {
    final textTheme = TextTheme.of(context);
    final book = _book;
    final books = widget.books;

    if (book == null) {
      return switch (books) {
        final books? => BibleBookPicker(books: books, onPicked: _pickBook),
        null when widget.booksFailed => Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 8,
          children: [
            const Text('تعذر تحميل أسفار الكتاب'),
            TextButton(
              key: ReadingItemFormKeys.retryBooks,
              onPressed: widget.onRetryBooks,
              child: const Text('إعادة المحاولة'),
            ),
          ],
        ),
        null => const Padding(
          padding: EdgeInsetsDirectional.all(24),
          child: Center(
            key: ReadingItemFormKeys.loadingBooks,
            child: CircularProgressIndicator(),
          ),
        ),
      };
    }
    final from = _chapters.start.round();
    final to = _chapters.end.round();

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        ListTile(
          contentPadding: EdgeInsetsDirectional.zero,
          leading: const Icon(Symbols.menu_book),
          title: Text(book.name, key: ReadingItemFormKeys.bookName),
          trailing: TextButton(
            key: ReadingItemFormKeys.changeBook,
            onPressed: () => setState(() => _book = null),
            child: const Text('تغيير'),
          ),
        ),
        Text(
          ReadingSpec(
            book: book.code,
            fromChapter: from,
            toChapter: to,
          ).chaptersInWords,
          key: ReadingItemFormKeys.chapters,
          style: textTheme.bodyLarge,
        ),
        if (book.chapters > 1)
          RangeSlider(
            key: ReadingItemFormKeys.chapterRange,
            values: _chapters,
            min: 1,
            max: book.chapters.toDouble(),
            divisions: book.chapters - 1,
            labels: RangeLabels(from.inArabicDigits, to.inArabicDigits),
            onChanged: (range) => setState(() => _chapters = range),
          ),
        Row(
          spacing: 8,
          children: [
            Expanded(
              child: Text('إصحاحات في اليوم', style: textTheme.bodyMedium),
            ),
            IconButton(
              key: ReadingItemFormKeys.decrementPerDay,
              tooltip: 'أقل',
              icon: const Icon(Symbols.remove),
              onPressed: _perDay <= 1 ? null : () => setState(() => _perDay--),
            ),
            Text(
              _perDay.inArabicDigits,
              key: ReadingItemFormKeys.perDay,
              style: textTheme.titleMedium,
            ),
            IconButton(
              key: ReadingItemFormKeys.incrementPerDay,
              tooltip: 'أكتر',
              icon: const Icon(Symbols.add),
              onPressed: _perDay >= ReadingSpec.maxChaptersPerDay
                  ? null
                  : () => setState(() => _perDay++),
            ),
          ],
        ),
        FilledButton(
          key: ReadingItemFormKeys.submit,
          onPressed: () => widget.onSubmit(
            NewReadingItem(
              book: book,
              fromChapter: from,
              toChapter: to,
              chaptersPerDay: _perDay,
            ),
          ),
          child: const Text('ضيف القراية'),
        ),
      ],
    );
  }

  /// Picks [book] and reads all of it by default.
  void _pickBook(BibleBook book) => setState(() {
    _book = book;
    _chapters = RangeValues(1, book.chapters.toDouble());
  });
}

abstract final class ReadingItemFormKeys extends WidgetKeys {
  static const Key loadingBooks = ValueKey(
    (ReadingItemFormKeys, #loadingBooks),
  );
  static const Key retryBooks = ValueKey((ReadingItemFormKeys, #retryBooks));
  static const Key bookName = ValueKey((ReadingItemFormKeys, #bookName));
  static const Key changeBook = ValueKey((ReadingItemFormKeys, #changeBook));
  static const Key chapters = ValueKey((ReadingItemFormKeys, #chapters));
  static const Key chapterRange = ValueKey(
    (ReadingItemFormKeys, #chapterRange),
  );
  static const Key perDay = ValueKey((ReadingItemFormKeys, #perDay));
  static const Key decrementPerDay = ValueKey(
    (ReadingItemFormKeys, #decrementPerDay),
  );
  static const Key incrementPerDay = ValueKey(
    (ReadingItemFormKeys, #incrementPerDay),
  );
  static const Key submit = ValueKey((ReadingItemFormKeys, #submit));
}
