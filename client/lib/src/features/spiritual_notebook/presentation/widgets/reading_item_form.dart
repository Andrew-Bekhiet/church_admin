import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/reading_form_controller.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/bible_book.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/new_rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/bible_book_picker.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/reading_chapters_form.dart';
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
  Widget build(BuildContext context) {
    final texts = Translations.of(context);

    return ListenableBuilder(
      listenable: _form.book,
      builder: (_, _) => switch ((_form.book.fieldValue, widget.books)) {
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
            Text(texts.notebookRules.readingItem.booksFailed),
            TextButton(
              key: ReadingItemFormKeys.retryBooks,
              onPressed: widget.onRetryBooks,
              child: Text(texts.notebook.actions.retry),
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
  }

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
}
