import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

class RuleQuestionList extends StatelessWidget {
  final List<RuleEntry> entries;
  final bool isRead;
  final List<CoreCohort> knownCohorts;
  final ValueChanged<RuleEntry>? onTap;

  const RuleQuestionList({
    required this.entries,
    required this.isRead,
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
            isRead: isRead,
            tags: switch (entry) {
              HeldRuleEntry(:final daysInWords) => [
                if (daysInWords != null) RuleTag(label: daysInWords),
                for (final source in entry.sources(known: knownCohorts))
                  RuleTag(label: source.label),
              ],

              OfferedRuleEntry() => const [],
            },
            onTap: onTap == null ? null : () => onTap(entry),
          ),
      ],
    );
  }
}
