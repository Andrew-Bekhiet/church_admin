import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_entry.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/own_items_section.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_add_item_button.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_sections_view.dart';
import 'package:material_ui/material_ui.dart';

class OwnItemsEditor extends StatelessWidget {
  final List<RuleEntry> entries;
  final bool isSaving;

  /// Whether questions can be written.
  final bool asksQuestions;

  final bool locksVerses;

  final ValueChanged<RuleEntry> onEditItem;
  final VoidCallback onAddItem;

  const OwnItemsEditor({
    required this.entries,
    required this.isSaving,
    required this.asksQuestions,
    required this.onEditItem,
    required this.onAddItem,
    this.locksVerses = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);

    return ListView(
      padding: const EdgeInsetsDirectional.only(
        start: 16,
        top: 12,
        end: 16,
        bottom: 24,
      ),
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(bottom: 16),
          child: Text(
            texts.notebookRules.ownItems.readersNote,
            key: OwnItemsEditorKeys.note,
          ),
        ),
        if (entries.isEmpty)
          Text(
            OwnItemsSection.invitationIn(
              texts,
              asksQuestions: asksQuestions,
            ),
            key: OwnItemsEditorKeys.empty,
          )
        else
          RuleSectionsView(
            entries: entries,
            locksQuestions: !asksQuestions,
            locksVerses: locksVerses,
            removedQuestionLabel: Translations.of(context)
                .notebookRules
                .item
                .removedOnSave,
            onTap: isSaving ? null : onEditItem,
          ),
        Padding(
          padding: const EdgeInsetsDirectional.only(top: 16),
          child: RuleAddItemButton(
            key: OwnItemsEditorKeys.addItem,
            offersQuestions: asksQuestions,
            onPressed: isSaving ? null : onAddItem,
          ),
        ),
      ],
    );
  }
}

abstract final class OwnItemsEditorKeys extends WidgetKeys {
  static const Key note = ValueKey((OwnItemsEditorKeys, #note));
  static const Key empty = ValueKey((OwnItemsEditorKeys, #empty));
  static const Key addItem = ValueKey((OwnItemsEditorKeys, #addItem));
}
