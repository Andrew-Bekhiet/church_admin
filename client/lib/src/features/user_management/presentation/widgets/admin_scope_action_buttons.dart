import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class AdminScopeActionButtons extends StatelessWidget {
  final void Function()? onDuplicate;
  final void Function() onDelete;

  const AdminScopeActionButtons({
    required this.onDuplicate,
    required this.onDelete,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (onDuplicate != null)
          FilledButton.tonalIcon(
            onPressed: onDuplicate,
            icon: const Icon(Symbols.content_copy),
            label: const Text('نسخ الأمانة'),
          ),
        FilledButton.tonalIcon(
          key: AdminScopeActionButtonsKeys.deleteButton,
          style: FilledButton.styleFrom(
            backgroundColor: ColorScheme.of(context).errorContainer,
            foregroundColor: ColorScheme.of(context).onErrorContainer,
          ),
          onPressed: onDelete,
          icon: const Icon(Symbols.cancel),
          label: const Text('إزالة الأمانة'),
        ),
      ],
    );
  }
}

abstract final class AdminScopeActionButtonsKeys extends WidgetKeys {
  static const Key deleteButton = ValueKey((
    AdminScopeActionButtonsKeys,
    #deleteButton,
  ));
}
