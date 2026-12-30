import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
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
    final texts = Translations.of(context).userManagement;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (onDuplicate != null)
          FilledButton.tonalIcon(
            onPressed: onDuplicate,
            icon: const Icon(Symbols.content_copy),
            label: Text(texts.adminScopeActions.duplicate),
          ),
        FilledButton.tonalIcon(
          key: AdminScopeActionButtonsKeys.deleteButton,
          style: FilledButton.styleFrom(
            backgroundColor: ColorScheme.of(context).errorContainer,
            foregroundColor: ColorScheme.of(context).onErrorContainer,
          ),
          onPressed: onDelete,
          icon: const Icon(Symbols.cancel),
          label: Text(texts.adminScopeActions.remove),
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
