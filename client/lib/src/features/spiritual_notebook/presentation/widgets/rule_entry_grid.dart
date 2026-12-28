import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

class RuleEntryGrid extends StatelessWidget {
  final int columns;
  final List<RuleEntry> entries;
  final bool isReadOnly;
  final List<CoreCohort> knownCohorts;
  final ValueChanged<RuleEntry>? onTap;
  final bool isReadersOwn;
  final bool locksVerses;
  final CairoDay? today;
  final CairoDay? endsOn;

  const RuleEntryGrid({
    required this.columns,
    required this.entries,
    required this.isReadOnly,
    this.knownCohorts = const [],
    this.isReadersOwn = false,
    this.locksVerses = false,
    this.onTap,
    this.today,
    this.endsOn,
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
            isReadOnly: isReadOnly,
            knownCohorts: knownCohorts,
            isReadersOwn: isReadersOwn,
            today: today,
            endsOn: endsOn,
            onTap:
                onTap == null ||
                    entry.item.verses is UnknownVerses ||
                    (locksVerses && entry.item.verses != null)
                ? null
                : () => onTap(entry),
          ),
      ],
    );
  }
}
