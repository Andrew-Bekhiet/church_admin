import 'package:church_admin/church_admin.dart';
import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';

/// A rule grouped by item, read or edited: [onTap] makes it an editor.
class RuleSectionsView extends StatelessWidget {
  static const int _prayersPerRow = 4;
  static const int _tilesPerRow = 3;

  final List<RuleEntry> entries;

  /// Null is the whole week.
  final int? weekday;
  final List<CoreCohort> knownCohorts;
  final ValueChanged<RuleEntry>? onTap;

  /// Keeps the questions part on screen even with no question.
  final Widget? questionsAction;

  const RuleSectionsView({
    required this.entries,
    this.knownCohorts = const [],
    this.weekday,
    this.onTap,
    this.questionsAction,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final shown = entries
        .where((entry) => entry.isShownOn(weekday))
        .groupListsBy((entry) => entry.section);

    return Column(
      key: RuleSectionsViewKeys.self,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        for (final section in RuleItemSection.values)
          if (shown.containsKey(section) || _staysWhenEmpty(section))
            Column(
              key: RuleSectionsViewKeys.sectionFor(section),
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                RuleSectionTitle(
                  title: section.label,
                  trailing: section == RuleItemSection.questions
                      ? questionsAction
                      : null,
                ),
                if (section == RuleItemSection.questions)
                  RuleQuestionList(
                    entries: shown[section] ?? const [],
                    weekday: weekday,
                    knownCohorts: knownCohorts,
                    onTap: onTap,
                  )
                else
                  RuleEntryGrid(
                    columns: _columnsOf(section),
                    entries: shown[section] ?? const [],
                    weekday: weekday,
                    knownCohorts: knownCohorts,
                    onTap: onTap,
                  ),
              ],
            ),
      ],
    );
  }

  bool _staysWhenEmpty(RuleItemSection section) =>
      section == RuleItemSection.questions && questionsAction != null;

  int _columnsOf(RuleItemSection section) =>
      section == RuleItemSection.prayers ? _prayersPerRow : _tilesPerRow;
}

abstract final class RuleSectionsViewKeys extends WidgetKeys {
  static const Key self = ValueKey((RuleSectionsViewKeys, #self));

  static Key sectionFor(RuleItemSection section) =>
      ValueKey((RuleSectionsViewKeys, #sectionFor, section));
}
