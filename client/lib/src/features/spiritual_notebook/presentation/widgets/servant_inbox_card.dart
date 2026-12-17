import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// The servant's notifications, newest first, and a button for the next
/// page.
class ServantInboxCard extends StatelessWidget {
  final List<InboxItem> items;
  final bool hasMore;

  /// The next page is on its way: the button waits for it.
  final bool isLoadingMore;
  final ValueChanged<InboxItem> onItemTap;
  final VoidCallback onLoadMore;

  const ServantInboxCard({
    required this.items,
    required this.hasMore,
    required this.isLoadingMore,
    required this.onItemTap,
    required this.onLoadMore,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    if (items.isEmpty) {
      return Card.outlined(
        key: ServantInboxCardKeys.self,
        color: colorScheme.surfaceContainerLowest,
        child: Padding(
          padding: const EdgeInsetsDirectional.all(14),
          child: Text(
            'مفيش إشعارات دلوقتي.',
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
              leading: Icon(
                item.isRead
                    ? Symbols.notifications
                    : Symbols.notifications_active,
                color: item.isRead
                    ? colorScheme.onSurfaceVariant
                    : colorScheme.primary,
              ),
              title: Text(item.title),
              subtitle: Text(item.body),
              onTap: () => onItemTap(item),
            ),
          ],
          if (hasMore) ...[
            const Divider(height: 1),
            TextButton(
              key: ServantInboxCardKeys.loadMoreButton,
              onPressed: isLoadingMore ? null : onLoadMore,
              child: const Text('عرض المزيد'),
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

  static Key itemFor(String id) =>
      ValueKey((ServantInboxCardKeys, #itemFor, id));
}
