import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

class RuleQuestionList extends StatelessWidget {
  final List<RuleEntry> entries;
  final bool isReadOnly;
  final List<CoreCohort> knownCohorts;
  final ValueChanged<RuleEntry>? onTap;

  final bool showsAnswerReader;
  final bool isReadersOwn;

  /// What a question taken out says of itself.
  final String? removedLabel;

  const RuleQuestionList({
    required this.entries,
    required this.isReadOnly,
    this.knownCohorts = const [],
    this.showsAnswerReader = false,
    this.isReadersOwn = false,
    this.removedLabel,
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
            isReadOnly: isReadOnly,
            knownCohorts: knownCohorts,
            showsAnswerReader: showsAnswerReader,
            isReadersOwn: isReadersOwn,
            removedLabel: removedLabel,
            onTap: onTap == null ? null : () => onTap(entry),
          ),
      ],
    );
  }
}

abstract final class RuleQuestionListKeys extends WidgetKeys {
  static Key daysFor(String key) =>
      ValueKey((RuleQuestionListKeys, #daysFor, key));
  static Key removedFor(String key) =>
      ValueKey((RuleQuestionListKeys, #removedFor, key));
}
