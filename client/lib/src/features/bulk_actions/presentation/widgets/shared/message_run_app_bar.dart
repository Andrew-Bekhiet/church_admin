import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/bulk_actions/utils/bulk_actions_phrases.dart';
import 'package:material_ui/material_ui.dart';

class MessageRunAppBar extends StatelessWidget implements PreferredSizeWidget {
  static const double _height = 64;

  final String title;
  final int selectedCount;
  final VoidCallback onCancel;

  @override
  Size get preferredSize => const Size.fromHeight(_height);

  const MessageRunAppBar({
    required this.title,
    required this.selectedCount,
    required this.onCancel,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);

    return AppBar(
      automaticallyImplyLeading: false,
      toolbarHeight: _height,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title),
          Text(
            BulkActionsPhrases.selectedInWords(selectedCount),
            key: MessageRunAppBarKeys.selectedCount,
            style: TextTheme.of(
              context,
            ).bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
          ),
        ],
      ),
      actions: [
        TextButton(
          key: MessageRunAppBarKeys.cancelButton,
          style: TextButton.styleFrom(foregroundColor: colorScheme.onSurface),
          onPressed: onCancel,
          child: Text(Translations.of(context).bulkActions.runAppBar.cancel),
        ),
      ],
    );
  }
}

abstract final class MessageRunAppBarKeys extends WidgetKeys {
  static const Key selectedCount = ValueKey((
    MessageRunAppBarKeys,
    #selectedCount,
  ));
  static const Key cancelButton = ValueKey((
    MessageRunAppBarKeys,
    #cancelButton,
  ));
}
