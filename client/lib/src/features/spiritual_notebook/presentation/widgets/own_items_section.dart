import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/own_items_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_entry.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/notebook_skeleton_shape.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/notebook_skeleton.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_section_title.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_sections_view.dart';
import 'package:material_ui/material_ui.dart';

/// What the servant added to his own rule, as saved, under that rule.
class OwnItemsSection extends StatelessWidget {
  static String invitationIn(
    Translations texts, {
    required bool asksQuestions,
  }) => asksQuestions
      ? texts.notebookRules.ownItems.invitationWithQuestions
      : texts.notebookRules.ownItems.invitation;

  final OwnItemsState state;
  final bool asksQuestions;
  final VoidCallback onAdd;
  final ValueChanged<RuleEntry> onItemTapped;
  final VoidCallback onRetry;

  const OwnItemsSection({
    required this.state,
    required this.asksQuestions,
    required this.onAdd,
    required this.onItemTapped,
    required this.onRetry,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);
    final textTheme = TextTheme.of(context);
    final mutedStyle = textTheme.bodyMedium?.copyWith(
      color: ColorScheme.of(context).onSurfaceVariant,
    );

    return switch (state) {
      OwnItemsLoading() => const NotebookSkeleton(
        key: OwnItemsSectionKeys.loading,
        shape: NotebookSkeletonShape.section,
      ),
      OwnItemsHidden() => const SizedBox.shrink(),
      OwnItemsLoadFailed() => Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        children: [
          Text(
            texts.notebookRules.ownItems.sectionLoadFailed,
            style: mutedStyle,
          ),
          TextButton(
            key: OwnItemsSectionKeys.retry,
            style: TextButton.styleFrom(
              foregroundColor: ColorScheme.of(context).onSurface,
            ),
            onPressed: onRetry,
            child: Text(texts.notebook.actions.tryAgain),
          ),
        ],
      ),
      final OwnItemsLoaded own => Column(
        key: OwnItemsSectionKeys.self,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          RuleSectionTitle(
            title: texts.notebookRules.ownItems.title,
            trailing: TextButton(
              key: OwnItemsSectionKeys.add,
              style: TextButton.styleFrom(
                foregroundColor: ColorScheme.of(context).onSurface,
              ),
              onPressed: onAdd,
              child: Text(texts.notebookRules.ownItems.add),
            ),
          ),
          if (own.savedWeek.entries case final entries when entries.isNotEmpty)
            RuleSectionsView(
              entries: entries,
              locksQuestions: !asksQuestions,
              onTap: onItemTapped,
            )
          else
            Text(
              invitationIn(texts, asksQuestions: asksQuestions),
              key: OwnItemsSectionKeys.empty,
              style: textTheme.bodyLarge,
            ),
          Text(
            texts.notebookRules.ownItems.readersNote,
            key: OwnItemsSectionKeys.note,
            style: mutedStyle,
          ),
        ],
      ),
    };
  }
}

abstract final class OwnItemsSectionKeys extends WidgetKeys {
  static const Key self = ValueKey((OwnItemsSectionKeys, #self));
  static const Key loading = ValueKey((OwnItemsSectionKeys, #loading));
  static const Key retry = ValueKey((OwnItemsSectionKeys, #retry));
  static const Key add = ValueKey((OwnItemsSectionKeys, #add));
  static const Key empty = ValueKey((OwnItemsSectionKeys, #empty));
  static const Key note = ValueKey((OwnItemsSectionKeys, #note));
}
