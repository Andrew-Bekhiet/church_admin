import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/inbox_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_inline_progress.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_progress_button_label.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// The servant's notifications, newest first, and a button for the next
/// page.
class ServantInboxCard extends StatelessWidget {
  static const double _iconSize = 24;

  final List<InboxItem> items;
  final bool hasMore;

  /// The next page is on its way: the button waits for it.
  final bool isLoadingMore;
  final ValueChanged<InboxItem> onItemTap;

  /// The items being marked read, by id.
  final Set<String> readingIds;
  final VoidCallback onLoadMore;

  const ServantInboxCard({
    required this.items,
    required this.hasMore,
    required this.isLoadingMore,
    required this.onItemTap,
    required this.onLoadMore,
    this.readingIds = const {},
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).notebookAccount;
    final colorScheme = ColorScheme.of(context);
    if (items.isEmpty) {
      return Card.outlined(
        key: ServantInboxCardKeys.self,
        color: colorScheme.surfaceContainerLowest,
        child: Padding(
          padding: const EdgeInsetsDirectional.all(14),
          child: Text(
            texts.inbox.empty,
            style: TextTheme.of(
              context,
            ).bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
          ),
        ),
      );
    }

    return Card.outlined(
      key: ServantInboxCardKeys.self,
      color: colorScheme.surfaceContainerLowest,
      child: Column(
        children: [
          for (final (i, item) in items.indexed) ...[
            if (i > 0) const Divider(height: 1),
            ListTile(
              key: ServantInboxCardKeys.itemFor(item.id),
              leading: readingIds.contains(item.id)
                  ? ServantInlineProgress(
                      progressKey: ServantInboxCardKeys.progressFor(item.id),
                      dimension: _iconSize,
                    )
                  : Icon(
                      item.isRead
                          ? Symbols.notifications
                          : Symbols.notifications_active,
                      color: item.isRead
                          ? colorScheme.onSurfaceVariant
                          : colorScheme.primary,
                    ),
              title: Text(item.title),
              subtitle: Text(item.body),
              onTap: readingIds.contains(item.id)
                  ? null
                  : () => onItemTap(item),
            ),
          ],
          if (hasMore) ...[
            const Divider(height: 1),
            TextButton(
              key: ServantInboxCardKeys.loadMoreButton,
              onPressed: isLoadingMore ? null : onLoadMore,
              child: ServantProgressButtonLabel.keepingSize(
                label: texts.inbox.loadMore,
                isInProgress: isLoadingMore,
                progressKey: ServantInboxCardKeys.loadMoreProgress,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

abstract final class ServantInboxCardKeys extends WidgetKeys {
  static const Key self = ValueKey((ServantInboxCardKeys, #self));
  static const Key loadMoreButton = ValueKey(
    (ServantInboxCardKeys, #loadMoreButton),
  );

  static const Key loadMoreProgress = ValueKey(
    (ServantInboxCardKeys, #loadMoreProgress),
  );

  static Key progressFor(String id) =>
      ValueKey((ServantInboxCardKeys, #progressFor, id));
  static Key itemFor(String id) =>
      ValueKey((ServantInboxCardKeys, #itemFor, id));
}
