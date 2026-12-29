import 'package:church_admin/church_admin.dart';
import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';

/// A rule grouped by item, edited or only read.
class RuleSectionsView extends StatelessWidget {
  static const int _prayersPerRow = 4;
  static const int _tilesPerRow = 3;

  final List<RuleEntry> entries;
  final bool isReadOnly;
  final List<CoreCohort> knownCohorts;

  /// None on a rule that is read, and while an edited one waits for a save.
  final ValueChanged<RuleEntry>? onTap;

  final bool showsAnswerReader;

  /// Questions are shown and take no tap.
  final bool locksQuestions;

  const RuleSectionsView({
    required this.entries,
    required this.onTap,
    this.knownCohorts = const [],
    this.showsAnswerReader = false,
    this.locksQuestions = false,
    super.key,
  }) : isReadOnly = false;

  const RuleSectionsView.readOnly({
    required this.entries,
    this.knownCohorts = const [],
    super.key,
  }) : isReadOnly = true,
       onTap = null,
       showsAnswerReader = false,
       locksQuestions = false;

  @override
  Widget build(BuildContext context) {
    final entriesBySection = entries.groupListsBy((entry) => entry.section);

    return Column(
      key: RuleSectionsViewKeys.self,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        for (final section in RuleItemSection.values)
          if (entriesBySection[section] case final entries?)
            Column(
              key: RuleSectionsViewKeys.sectionFor(section),
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                RuleSectionTitle(title: section.label),
                if (section == RuleItemSection.questions)
                  RuleQuestionList(
                    entries: entries,
                    isReadOnly: isReadOnly,
                    knownCohorts: knownCohorts,
                    onTap: locksQuestions ? null : onTap,
                    showsAnswerReader: showsAnswerReader,
                  )
                else
                  RuleEntryGrid(
                    columns: section == RuleItemSection.prayers
                        ? _prayersPerRow
                        : _tilesPerRow,
                    entries: entries,
                    isReadOnly: isReadOnly,
                    knownCohorts: knownCohorts,
                    onTap: onTap,
                  ),
              ],
            ),
      ],
    );
  }
}

abstract final class RuleSectionsViewKeys extends WidgetKeys {
  static const Key self = ValueKey((RuleSectionsViewKeys, #self));

  static Key sectionFor(RuleItemSection section) =>
      ValueKey((RuleSectionsViewKeys, #sectionFor, section));
}
