import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/add_rule_item_choice.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/rule_verses_sheet.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class RuleVersesHeader extends StatelessWidget {
  final VoidCallback onClose;

  const RuleVersesHeader({required this.onClose, super.key});

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);

    return Row(
      children: [
        Expanded(
          child: Text(
            texts.notebookRules.addItem.choice(
              choice: AddRuleItemChoice.verses,
            ),
            style: TextTheme.of(context).titleLarge,
          ),
        ),
        IconButton(
          key: RuleVersesSheetKeys.close,
          tooltip: texts.notebook.actions.close,
          icon: const Icon(Symbols.close),
          onPressed: onClose,
        ),
      ],
    );
  }
}
