import 'package:church_admin/church_admin.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

class MessageRunAppBar extends StatelessWidget implements PreferredSizeWidget {
  static const double _height = 64;

  final String title;
  final int selectedCount;

  @override
  Size get preferredSize => const Size.fromHeight(_height);

  const MessageRunAppBar({
    required this.title,
    required this.selectedCount,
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
            Intl.plural(
              selectedCount,
              one: 'محدد واحد',
              two: 'محددان',
              few: '${selectedCount.inArabicDigits} محددين',
              many: '${selectedCount.inArabicDigits} محددًا',
              other: '${selectedCount.inArabicDigits} محدد',
              locale: BulkActionsPhrases.locale,
            ),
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
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('إلغاء'),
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
