import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

class RuleQuestionList extends StatelessWidget {
  final List<RuleEntry> entries;
  final List<CoreCohort> knownCohorts;
  final ValueChanged<RuleEntry>? onTap;

  const RuleQuestionList({
    required this.entries,
    this.knownCohorts = const [],
    this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final onTap = this.onTap;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        for (final entry in entries)
          RuleQuestionCard(
            entry: entry,
            tags: switch (entry) {
              HeldRuleEntry(:final daysInWords) => [
                if (daysInWords != null) RuleTag(label: daysInWords),
                if (entry.sourceInWords(known: knownCohorts) case final source?)
                  RuleTag(label: source),
              ],

              OfferedRuleEntry() => const [],
            },
            onTap: onTap == null ? null : () => onTap(entry),
          ),
      ],
    );
  }
}
