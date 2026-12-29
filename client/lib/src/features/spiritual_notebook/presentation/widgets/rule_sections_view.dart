import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_entry.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item_section.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_entry_grid.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_questions_section.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_section_title.dart';
import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';

/// A rule grouped by item, edited or only read.
class RuleSectionsView extends StatelessWidget {
  static const int _prayersPerRow = 4;
  static const int _tilesPerRow = 3;

  final List<RuleEntry> entries;
  final bool isReadOnly;

  /// Whether a read rule is the reader's own.
  final bool isReadersOwn;
  final List<CoreCohort> knownCohorts;

  /// None on a rule that is read, and while an edited one waits for a save.
  final ValueChanged<RuleEntry>? onTap;

  /// Questions are shown and take no tap.
  final bool locksQuestions;

  final bool locksVerses;

  /// With it the questions show even when there are none. Closed while
  /// [onTap] is none.
  final VoidCallback? onStandingQuestions;

  /// What a question taken out says of itself, where not the usual.
  final String? removedQuestionLabel;

  final CairoDay? today;

  final CairoDay? endsOn;

  const RuleSectionsView({
    required this.entries,
    required this.onTap,
    this.knownCohorts = const [],
    this.locksQuestions = false,
    this.locksVerses = false,
    this.onStandingQuestions,
    this.removedQuestionLabel,
    this.today,
    this.endsOn,
    super.key,
  }) : isReadOnly = false,
       isReadersOwn = false;

  const RuleSectionsView.readOnly({
    required this.entries,
    this.knownCohorts = const [],
    this.isReadersOwn = false,
    this.today,
    super.key,
  }) : isReadOnly = true,
       onTap = null,
       locksQuestions = false,
       locksVerses = false,
       onStandingQuestions = null,
       removedQuestionLabel = null,
       endsOn = null;

  @override
  Widget build(BuildContext context) {
    final entriesBySection = entries.groupListsBy((entry) => entry.section);

    return Column(
      key: RuleSectionsViewKeys.self,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        for (final section in RuleItemSection.values)
          if (section == RuleItemSection.questions &&
              (entriesBySection.containsKey(section) ||
                  onStandingQuestions != null))
            RuleQuestionsSection(
              key: RuleSectionsViewKeys.sectionFor(section),
              entries: entriesBySection[section] ?? const [],
              knownCohorts: knownCohorts,
              onTap: onTap,
              locksQuestions: locksQuestions,
              isReadOnly: isReadOnly,
              isReadersOwn: isReadersOwn,
              onStandingQuestions: onStandingQuestions,
              removedLabel: removedQuestionLabel,
            )
          else if (entriesBySection[section] case final entries?)
            Column(
              key: RuleSectionsViewKeys.sectionFor(section),
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                RuleSectionTitle(
                  title: Translations.of(context).notebookRules
                      .itemSection(section: section),
                ),
                RuleEntryGrid(
                  columns: section == RuleItemSection.prayers
                      ? _prayersPerRow
                      : _tilesPerRow,
                  entries: entries,
                  isReadOnly: isReadOnly,
                  isReadersOwn: isReadersOwn,
                  knownCohorts: knownCohorts,
                  onTap: onTap,
                  locksVerses: locksVerses,
                  today: today,
                  endsOn: endsOn,
                ),
              ],
            ),
      ],
    );
  }
}

abstract final class RuleSectionsViewKeys extends WidgetKeys {
  static const Key self = ValueKey((RuleSectionsViewKeys, #self));
  static const Key standingQuestions = ValueKey(
    (RuleSectionsViewKeys, #standingQuestions),
  );

  static Key sectionFor(RuleItemSection section) =>
      ValueKey((RuleSectionsViewKeys, #sectionFor, section));
}
