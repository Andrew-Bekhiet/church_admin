import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/attendance_breakdown_row.dart';
import 'package:church_admin/src/features/data_analysis/presentation/utils/attendance_breakdown_row_texts.dart';
import 'package:church_admin/src/features/data_analysis/presentation/utils/attendance_counts_label.dart';
import 'package:material_ui/material_ui.dart';

class AttendanceBreakdownRowTile extends StatelessWidget {
  final AttendanceBreakdownRow row;
  final Color color;

  const AttendanceBreakdownRowTile({
    required this.row,
    required this.color,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);
    final textTheme = TextTheme.of(context);
    final colorScheme = ColorScheme.of(context);
    final hasSlice = row.counts.attended > 0;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      child: Row(
        spacing: 10,
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: hasSlice ? color : null,
              border: hasSlice
                  ? null
                  : Border.all(color: colorScheme.outline, width: 1.5),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(row.nameIn(texts), style: textTheme.bodyMedium),
                if (row.countsByGenderIn(texts) case final label?)
                  Text(
                    label,
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          Text(
            row.counts.labelIn(texts),
            style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
