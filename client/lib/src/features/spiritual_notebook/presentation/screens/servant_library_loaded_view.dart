import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_library_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/library_book.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_library_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/core_status_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_inline_progress.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_library_book_tile.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_stat_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_stat_card_row.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// The books, and adding and removing them for the priest.
class ServantLibraryLoadedView extends StatelessWidget {
  // The size a button gives its icon.
  static const double _iconSize = 18;

  final ServantLibraryLoaded state;
  final Future<void> Function() onRefresh;
  final VoidCallback onAddBook;
  final ValueChanged<LibraryBook> onDeleteBook;
  final ValueChanged<LibraryBook> onOpenBook;

  /// A book is being added, or those in [deletingBookIds] removed.
  final bool isAdding;
  final Set<String> deletingBookIds;

  const ServantLibraryLoadedView({
    required this.state,
    required this.onRefresh,
    required this.onAddBook,
    required this.onDeleteBook,
    required this.onOpenBook,
    this.isAdding = false,
    this.deletingBookIds = const {},
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).notebookLibrary;
    final textTheme = TextTheme.of(context);
    final colorScheme = ColorScheme.of(context);
    final isSubmitting = state is ServantLibrarySubmitting;

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        padding: const EdgeInsetsDirectional.only(
          start: 16,
          top: 12,
          end: 16,
          bottom: 24,
        ),
        children: [
          Text(
            texts.intro,
            style: textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 14),
          ServantStatCardRow(
            cards: [
              ServantStatCard(
                value: state.books.length.inArabicDigits,
                label: texts.stats.books,
              ),
              ServantStatCard(
                value: state.totalFinished.inArabicDigits,
                label: texts.stats.finished,
              ),
              ServantStatCard(
                value: state.totalOpened.inArabicDigits,
                label: texts.stats.opened,
              ),
            ],
          ),
          if (state.canManageBooks) ...[
            const SizedBox(height: 12),
            FilledButton.icon(
              key: ServantLibraryScreenKeys.addBookButton,
              onPressed: isSubmitting ? null : onAddBook,
              icon: isAdding
                  ? const ServantInlineProgress(
                      progressKey: ServantLibraryScreenKeys.addBookProgress,
                      dimension: _iconSize,
                    )
                  : const Icon(Symbols.add),
              label: Text(texts.addBook),
            ),
          ],
          const SizedBox(height: 16),
          if (state.books.isEmpty)
            CoreStatusView(
              key: ServantLibraryScreenKeys.emptyState,
              icon: Symbols.menu_book,
              title: texts.emptyTitle,
              subtitle: texts.emptyHint,
            )
          else
            Card.outlined(
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  for (final (index, book) in state.books.indexed) ...[
                    if (index > 0) const Divider(height: 1),
                    ServantLibraryBookTile(
                      key: ServantLibraryScreenKeys.bookTileFor(book.id),
                      book: book,
                      isSubmitting: isSubmitting,
                      isDeleting: deletingBookIds.contains(book.id),
                      onOpen: () => onOpenBook(book),
                      onDelete: state.canManageBooks
                          ? () => onDeleteBook(book)
                          : null,
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}
