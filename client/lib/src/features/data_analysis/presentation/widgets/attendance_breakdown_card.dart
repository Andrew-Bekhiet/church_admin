import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Shows the total under the pie while closed, and as the last line of the list
/// while open.
class AttendanceBreakdownCard extends StatefulWidget {
  final AttendanceBreakdown breakdown;

  /// One colour for each row of [breakdown].
  final List<Color> colors;

  const AttendanceBreakdownCard({
    required this.breakdown,
    required this.colors,
    super.key,
  });

  @override
  State<AttendanceBreakdownCard> createState() =>
      _AttendanceBreakdownCardState();
}

abstract final class AttendanceBreakdownCardKeys extends WidgetKeys {
  static const Key header = ValueKey((AttendanceBreakdownCardKeys, #header));
  static const Key totalUnderPie = ValueKey((
    AttendanceBreakdownCardKeys,
    #totalUnderPie,
  ));
  static const Key totalLine = ValueKey((
    AttendanceBreakdownCardKeys,
    #totalLine,
  ));
  static Key rowFor(int index) =>
      ValueKey((AttendanceBreakdownCardKeys, #rowFor, index));
}

class _AttendanceBreakdownCardState extends State<AttendanceBreakdownCard> {
  final ExpansibleController _expansion = ExpansibleController();

  @override
  Widget build(BuildContext context) {
    final textTheme = TextTheme.of(context);
    final colorScheme = ColorScheme.of(context);
    final breakdown = widget.breakdown;

    return Material(
      color: colorScheme.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: Expansible(
        controller: _expansion,
        headerBuilder: (context, animation) => MergeSemantics(
          child: Semantics(
            button: true,
            expanded: _expansion.isExpanded,
            child: InkWell(
              key: AttendanceBreakdownCardKeys.header,
              onTap: _toggleExpansion,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            breakdown.audience.label,
                            style: textTheme.titleMedium,
                          ),
                        ),
                        RotationTransition(
                          turns: animation.drive(Tween(begin: 0, end: 0.5)),
                          child: const Icon(Symbols.expand_more),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: AttendanceBreakdownPie(
                          rows: breakdown.rows,
                          colors: widget.colors,
                        ),
                      ),
                    ),
                    if (!animation.isCompleted)
                      SizeTransition(
                        sizeFactor: ReverseAnimation(animation),
                        child: FadeTransition(
                          opacity: ReverseAnimation(animation),
                          child: SizedBox(
                            key: AttendanceBreakdownCardKeys.totalUnderPie,
                            width: double.infinity,
                            child: Column(
                              children: [
                                Text(
                                  breakdown.counts.rateLabel,
                                  style: textTheme.headlineSmall,
                                ),
                                Text(
                                  breakdown.counts.label,
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
        bodyBuilder: (context, animation) => FadeTransition(
          opacity: animation,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              children: [
                for (final (index, row) in breakdown.rows.indexed)
                  AttendanceBreakdownRowTile(
                    key: AttendanceBreakdownCardKeys.rowFor(index),
                    row: row,
                    color: widget.colors[index],
                  ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 4),
                  child: Divider(),
                ),
                Padding(
                  key: AttendanceBreakdownCardKeys.totalLine,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: MergeSemantics(
                    child: DefaultTextStyle.merge(
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      child: Row(
                        spacing: 16,
                        children: [
                          const Expanded(child: Text('الإجمالي')),
                          Text(breakdown.counts.rateLabel),
                          Text(breakdown.counts.label),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _toggleExpansion() =>
      _expansion.isExpanded ? _expansion.collapse() : _expansion.expand();

  @override
  void dispose() {
    _expansion.dispose();
    super.dispose();
  }
}
