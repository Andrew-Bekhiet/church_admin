import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

class RuleQuestionList extends StatelessWidget {
  final List<RuleEntry> entries;
  final int? weekday;
  final List<CoreCohort> knownCohorts;
  final ValueChanged<RuleEntry>? onTap;

  const RuleQuestionList({
    required this.entries,
    this.knownCohorts = const [],
    this.weekday,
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
            tags: [
              if (entry.daysInWords(weekday) case final days?)
                RuleTag(label: days),
              if (entry.sourceInWords(weekday, known: knownCohorts)
                  case final source?)
                RuleTag(label: source),
            ],
            onTap: onTap == null ? null : () => onTap(entry),
          ),
      ],
    );
  }
}
