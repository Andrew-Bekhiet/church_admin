import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

class RuleEntryGrid extends StatelessWidget {
  final int columns;
  final List<RuleEntry> entries;
  final int? weekday;
  final List<CoreCohort> knownCohorts;
  final ValueChanged<RuleEntry>? onTap;

  const RuleEntryGrid({
    required this.columns,
    required this.entries,
    this.knownCohorts = const [],
    this.weekday,
    this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final onTap = this.onTap;

    return RuleTileGrid(
      columns: columns,
      children: [
        for (final entry in entries)
          RuleEntryTile(
            entry: entry,
            weekday: weekday,
            knownCohorts: knownCohorts,
            onTap: onTap == null ? null : () => onTap(entry),
          ),
      ],
    );
  }
}
