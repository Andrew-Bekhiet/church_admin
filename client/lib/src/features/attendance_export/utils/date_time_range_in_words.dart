import 'package:church_admin/church_admin.dart';
import 'package:intl/intl.dart';

extension DateTimeRangeInWords on DateTimeRange {
  String get inWords {
    final dateFormat = DateFormat.yMMMEd('ar-EG');

    return isSingleDay
        ? dateFormat.format(start)
        : 'من ${dateFormat.format(start)}\nإلى ${dateFormat.format(end)}';
  }
}
