import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// The books, and adding and removing them for the priest.
class ServantLibraryLoadedView extends StatelessWidget {
  final ServantLibraryLoaded state;
  final Future<void> Function() onRefresh;
  final VoidCallback onAddBook;
  final ValueChanged<LibraryBook> onDeleteBook;
  final ValueChanged<LibraryBook> onOpenBook;

  const ServantLibraryLoadedView({
    required this.state,
    required this.onRefresh,
    required this.onAddBook,
    required this.onDeleteBook,
    required this.onOpenBook,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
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
            'المكتبة',
            style: textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            'اقرا، وشارك الكتب مع فصلك',
            style: textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            spacing: 8,
            children: [
              Expanded(
                child: ServantStatCard(
                  value: '${state.books.length}',
                  label: 'كتاب',
                ),
              ),
              Expanded(
                child: ServantStatCard(
                  value: '${state.totalFinished}',
                  label: 'خلّصوا كتاب',
                ),
              ),
              Expanded(
                child: ServantStatCard(
                  value: '${state.totalOpened}',
                  label: 'فتحوا كتب',
                ),
              ),
            ],
          ),
          if (state.canManageBooks) ...[
            const SizedBox(height: 12),
            FilledButton.icon(
              key: ServantLibraryScreenKeys.addBookButton,
              onPressed: isSubmitting ? null : onAddBook,
              icon: const Icon(Symbols.add),
              label: const Text('ضيف كتاب'),
            ),
          ],
          const SizedBox(height: 16),
          if (state.books.isEmpty)
            const CoreStatusView(
              key: ServantLibraryScreenKeys.emptyState,
              icon: Symbols.menu_book,
              title: 'مفيش كتب في المكتبة لسه',
              subtitle: 'الكتب اللي بيضيفها الأب الكاهن هتظهر هنا.',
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
