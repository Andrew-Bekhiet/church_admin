import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:material_ui/material_ui.dart';

/// The way to add an item to a rule. The theme's outlined button is tan on
/// the light page, too faint to read.
class RuleAddItemButton extends StatelessWidget {
  final VoidCallback? onPressed;

  final bool offersQuestions;

  const RuleAddItemButton({
    required this.onPressed,
    this.offersQuestions = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).notebookRules;

    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        foregroundColor: ColorScheme.of(context).onSurface,
      ),
      onPressed: onPressed,
      child: Text(
        offersQuestions ? texts.addItem.itemOrQuestion : texts.addItem.title,
      ),
    );
  }
}
