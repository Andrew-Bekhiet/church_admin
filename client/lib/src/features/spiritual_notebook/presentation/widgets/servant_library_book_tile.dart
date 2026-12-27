import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/library_book.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_inline_progress.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class ServantLibraryBookTile extends StatelessWidget {
  final LibraryBook book;
  final VoidCallback onOpen;

  /// Null hides «مسح الكتاب»: only the priest removes books.
  final VoidCallback? onDelete;
  final bool isSubmitting;

  /// This book is being removed.
  final bool isDeleting;

  const ServantLibraryBookTile({
    required this.book,
    required this.onOpen,
    required this.isSubmitting,
    this.isDeleting = false,
    this.onDelete,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);
    final colorScheme = ColorScheme.of(context);

    return ListTile(
      leading: CircleAvatar(
        backgroundColor: colorScheme.primaryContainer,
        foregroundColor: colorScheme.onPrimaryContainer,
        child: const Icon(Symbols.menu_book),
      ),
      title: Text(book.title),
      subtitle: Text(
        [
          ?book.category,
          if (book.pages case final pages?)
            texts.notebookLibrary.book.pages(count: pages.inArabicDigits),
          texts.notebookLibrary.book.opened(
            count: book.openedCount.inArabicDigits,
          ),
          texts.notebookLibrary.book.finished(
            count: book.finishedCount.inArabicDigits,
          ),
        ].join(texts.notebook.listSeparator),
      ),
      onTap: onOpen,
      trailing: switch (onDelete) {
        _? when isDeleting => SizedBox.square(
          dimension: kMinInteractiveDimension,
          child: Center(
            child: ServantInlineProgress(
              progressKey: ServantLibraryBookTileKeys.deleteProgressFor(
                book.id,
              ),
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        final delete? => IconButton(
          key: ServantLibraryBookTileKeys.deleteFor(book.id),
          tooltip: texts.notebookLibrary.book.delete,
          icon: const Icon(Symbols.delete_outline),
          onPressed: isSubmitting ? null : delete,
        ),
        null => const Icon(Symbols.open_in_new),
      },
    );
  }
}

abstract final class ServantLibraryBookTileKeys extends WidgetKeys {
  static Key deleteProgressFor(String bookId) =>
      ValueKey((ServantLibraryBookTileKeys, #deleteProgressFor, bookId));

  static Key deleteFor(String bookId) =>
      ValueKey((ServantLibraryBookTileKeys, #deleteFor, bookId));
}
