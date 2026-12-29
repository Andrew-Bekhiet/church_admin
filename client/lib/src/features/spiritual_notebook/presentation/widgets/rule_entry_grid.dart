import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_entry.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_verses.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_entry_tile.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_tile_grid.dart';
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
