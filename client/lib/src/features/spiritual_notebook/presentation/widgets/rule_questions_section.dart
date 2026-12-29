import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_entry.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item_section.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_question_list.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_section_title.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_sections_view.dart';
import 'package:material_ui/material_ui.dart';

/// A rule's questions under their title, with the way to the standing ones.
class RuleQuestionsSection extends StatelessWidget {
  final List<RuleEntry> entries;
  final List<CoreCohort> knownCohorts;
  final ValueChanged<RuleEntry>? onTap;

  /// Questions are shown and take no tap.
  final bool locksQuestions;

  final bool isReadOnly;
  final bool isReadersOwn;

  /// Closed while [onTap] is none.
  final VoidCallback? onStandingQuestions;

  final String? removedLabel;

  const RuleQuestionsSection({
    required this.entries,
    required this.knownCohorts,
    required this.onTap,
    required this.locksQuestions,
    required this.isReadOnly,
    required this.onStandingQuestions,
    this.isReadersOwn = false,
    this.removedLabel,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        RuleSectionTitle(
          title: texts.notebookRules.itemSection(
            section: RuleItemSection.questions,
          ),
          trailing: onStandingQuestions == null
              ? null
              : TextButton(
                  key: RuleSectionsViewKeys.standingQuestions,
                  style: TextButton.styleFrom(
                    foregroundColor: ColorScheme.of(context).onSurface,
                  ),
                  onPressed: onTap == null ? null : onStandingQuestions,
                  child: Text(texts.notebookAnswers.question.standingTitle),
                ),
        ),
        RuleQuestionList(
          entries: entries,
          knownCohorts: knownCohorts,
          onTap: locksQuestions ? null : onTap,
          showsAnswerReader: onStandingQuestions != null,
          isReadOnly: isReadOnly,
          isReadersOwn: isReadersOwn,
          removedLabel: removedLabel,
        ),
      ],
    );
  }
}
