import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:material_ui/material_ui.dart';

class RemoveRuleItemButton extends StatelessWidget {
  final VoidCallback onPressed;

  const RemoveRuleItemButton({required this.onPressed, super.key});

  @override
  Widget build(BuildContext context) => TextButton(
    style: TextButton.styleFrom(
      foregroundColor: ColorScheme.of(context).error,
    ),
    onPressed: onPressed,
    child: Text(Translations.of(context).notebookRules.item.remove),
  );
}
