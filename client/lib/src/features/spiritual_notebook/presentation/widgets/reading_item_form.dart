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
  final _form = ReadingFormController();
  late final _fields = Listenable.merge([
    _form.book,
    _form.fromChapter,
    _form.toChapter,
    _form.perDay,
  ]);

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _fields,
    builder: (context, _) {
      final textTheme = TextTheme.of(context);
      final book = _form.book.fieldValue;
      final books = widget.books;

      if (book == null) {
        return switch (books) {
          final books? => BibleBookPicker(
            books: books,
            onPicked: _form.pickBook,
          ),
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
      final (:from, :to) = _form.sliderRange;
      final typed = _form.typedRange;
      final perDay = _form.perDay.fieldValue;
      final rangeError = _form.rangeError;
      final reading = _form.validatedReading();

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
              onPressed: () => _form.book.setValue(null),
              child: const Text('تغيير'),
            ),
          ),
          Text(
            typed == null
                ? ''
                : ReadingSpec(
                    book: book.code,
                    fromChapter: typed.from,
                    toChapter: typed.to,
                  ).chaptersInWords,
            key: ReadingItemFormKeys.chapters,
            style: textTheme.bodyLarge,
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              Expanded(
                child: AdvancedTextInput<ReadingRangeError>(
                  key: ReadingItemFormKeys.fromChapter,
                  field: _form.fromChapter,
                  translateError: (_) => '',
                  labelText: 'من إصحاح',
                  keyboardType: TextInputType.number,
                ),
              ),
              Expanded(
                child: AdvancedTextInput<ReadingRangeError>(
                  key: ReadingItemFormKeys.toChapter,
                  field: _form.toChapter,
                  translateError: (_) => '',
                  labelText: 'لحد إصحاح',
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                ),
              ),
            ],
          ),
          if (rangeError != null)
            Text(
              rangeError.messageFor(book),
              key: ReadingItemFormKeys.chaptersError,
              style: textTheme.bodySmall?.copyWith(
                color: ColorScheme.of(context).error,
              ),
            ),
          if (book.chapters > 1)
            RangeSlider(
              key: ReadingItemFormKeys.chapterRange,
              values: RangeValues(from.toDouble(), to.toDouble()),
              min: 1,
              max: book.chapters.toDouble(),
              divisions: book.chapters - 1,
              labels: RangeLabels(from.inArabicDigits, to.inArabicDigits),
              onChanged: (range) => _form.showChapters(
                from: range.start.round(),
                to: range.end.round(),
              ),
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
                onPressed: perDay <= 1 ? null : () => _form.stepPerDay(-1),
              ),
              Text(
                perDay.inArabicDigits,
                key: ReadingItemFormKeys.perDay,
                style: textTheme.titleMedium,
              ),
              IconButton(
                key: ReadingItemFormKeys.incrementPerDay,
                tooltip: 'أكتر',
                icon: const Icon(Symbols.add),
                onPressed: perDay >= ReadingSpec.maxChaptersPerDay
                    ? null
                    : () => _form.stepPerDay(1),
              ),
            ],
          ),
          FilledButton(
            key: ReadingItemFormKeys.submit,
            onPressed: reading == null ? null : () => widget.onSubmit(reading),
            child: const Text('ضيف القراية'),
          ),
        ],
      );
    },
  );

  @override
  void dispose() {
    _form.dispose();

    super.dispose();
  }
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
  static const Key fromChapter = ValueKey((ReadingItemFormKeys, #fromChapter));
  static const Key toChapter = ValueKey((ReadingItemFormKeys, #toChapter));
  static const Key chaptersError = ValueKey(
    (ReadingItemFormKeys, #chaptersError),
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
