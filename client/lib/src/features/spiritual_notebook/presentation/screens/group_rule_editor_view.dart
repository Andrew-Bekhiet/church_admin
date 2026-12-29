import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/group_rule_editor_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_entry.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/group_rule_draft_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/announced_error_text.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/group_rule_settings_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_add_item_button.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_sections_view.dart';
import 'package:material_ui/material_ui.dart';

class GroupRuleEditorView extends StatelessWidget {
  final GroupRuleEditorState state;
  final String title;
  final ValueChanged<RuleEntry> onEditItem;
  final VoidCallback onOpenSettings;
  final VoidCallback onAddItem;

  /// Put on the words that say what stops a save.
  final Key? problemKey;

  final VoidCallback? onStandingQuestions;

  final bool locksVerses;

  bool get asksQuestions => onStandingQuestions != null;

  const GroupRuleEditorView({
    required this.state,
    required this.title,
    required this.onEditItem,
    required this.onOpenSettings,
    required this.onAddItem,
    this.locksVerses = false,
    this.onStandingQuestions,
    this.problemKey,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).notebookRules;
    final textTheme = TextTheme.of(context);
    final colorScheme = ColorScheme.of(context);
    final isSaving = state.isSaving;

    return SingleChildScrollView(
      padding: const EdgeInsetsDirectional.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          GroupRuleSettingsCard(
            title: title,
            draft: state.draft,
            onChange: isSaving ? null : onOpenSettings,
            error: switch (state.datesProblem) {
              final problem? => texts.groupRuleEditor.problem(
                problem: problem,
              ),
              null => null,
            },
            problemKey: problemKey,
          ),
          if (state.itemsProblem case final problem?)
            AnnouncedErrorText(
              state.draft.problemInWords(problem),
              key: problemKey,
              textKey: GroupRuleEditorViewKeys.itemsProblem,
            ),
          Text(
            texts.ruleEditor.tapHint,
            style: textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          if (state.draft.listedItems.isEmpty)
            Text(
              texts.groupRuleEditor.noItems,
              key: GroupRuleEditorViewKeys.noItemsYet,
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          RuleSectionsView(
            entries: state.draft.entries,
            today: state.draft.today,
            endsOn: state.draft.endsOn,
            onTap: isSaving ? null : onEditItem,
            locksQuestions: !asksQuestions,
            locksVerses: locksVerses,
            onStandingQuestions: onStandingQuestions,
          ),
          RuleAddItemButton(
            key: GroupRuleEditorViewKeys.addItem,
            offersQuestions: asksQuestions,
            onPressed: isSaving ? null : onAddItem,
          ),
        ],
      ),
    );
  }
}

abstract final class GroupRuleEditorViewKeys extends WidgetKeys {
  static const Key addItem = ValueKey((GroupRuleEditorViewKeys, #addItem));
  static const Key noItemsYet = ValueKey(
    (GroupRuleEditorViewKeys, #noItemsYet),
  );
  static const Key itemsProblem = ValueKey(
    (GroupRuleEditorViewKeys, #itemsProblem),
  );
}
