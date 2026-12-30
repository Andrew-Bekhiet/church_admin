import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/data_analysis/utils/date_time_range_single_day.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart' show DateTimeRange;

extension DateTimeRangeInWords on DateTimeRange {
  String inWordsOf(Translations texts) {
    final dateFormat = DateFormat.yMMMEd('ar-EG');

    return isSingleDay
        ? dateFormat.format(start)
        : texts.attendanceExport.period.range(
            start: dateFormat.format(start),
            end: dateFormat.format(end),
          );
  }
}
