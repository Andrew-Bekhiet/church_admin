import 'package:church_admin/church_admin.dart';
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
      title: 'تعذر تحميل أسفار الكتاب',
      message: error.userMessage,
      onRetry: onRetry,
    ),
    BibleBooksNotAsked() || BibleBooksLoading() => const Padding(
      padding: EdgeInsetsDirectional.all(24),
      child: Center(child: CircularProgressIndicator()),
    ),
  };
}
