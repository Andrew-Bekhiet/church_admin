import 'package:church_admin/church_admin.dart';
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

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _form.book,
    builder: (context, _) => switch ((_form.book.fieldValue, widget.books)) {
      (final book?, _) => ReadingChaptersForm(
        form: _form,
        book: book,
        onSubmit: widget.onSubmit,
      ),
      (null, final books?) => BibleBookPicker(
        books: books,
        onPicked: _form.pickBook,
      ),
      (null, null) when widget.booksFailed => Column(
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
      (null, null) => const Padding(
        padding: EdgeInsetsDirectional.all(24),
        child: Center(
          key: ReadingItemFormKeys.loadingBooks,
          child: CircularProgressIndicator(),
        ),
      ),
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
