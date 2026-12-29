import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/bible_books_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/bible_book.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/core_api_exception_user_message.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/bible_book_picker.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/core_status_view.dart';
import 'package:material_ui/material_ui.dart';

class BibleBooksChooser extends StatelessWidget {
  final BibleBooksState books;
  final ValueChanged<BibleBook> onPicked;
  final VoidCallback onRetry;

  const BibleBooksChooser({
    required this.books,
    required this.onPicked,
    required this.onRetry,
    super.key,
  });

  @override
  Widget build(BuildContext context) => switch (books) {
    BibleBooksLoaded(:final books) => BibleBookPicker(
      books: books,
      onPicked: onPicked,
    ),
    BibleBooksFailed(:final error) => CoreStatusView.retryableError(
      title: Translations.of(context).notebookRules.readingItem.booksFailed,
      message: error.userMessage,
      onRetry: onRetry,
    ),
    BibleBooksNotAsked() || BibleBooksLoading() => const Padding(
      padding: EdgeInsetsDirectional.all(24),
      child: Center(child: CircularProgressIndicator()),
    ),
  };
}
