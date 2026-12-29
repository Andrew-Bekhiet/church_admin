import 'package:church_admin/src/core/utils/date_time_extensions.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:material_ui/material_ui.dart' show DateTimeRange;

sealed class CustomRangePickOutcome {
  Json get properties;

  const CustomRangePickOutcome();
}

final class CustomRangePicked extends CustomRangePickOutcome {
  final DateTimeRange range;

  @override
  Json get properties => {
    'is_cancelled': false,
    'range_days': range.inclusiveCalendarDays,
  };

  const CustomRangePicked(this.range);
}

final class CustomRangePickCancelled extends CustomRangePickOutcome {
  @override
  Json get properties => const {
    'is_cancelled': true,
    'range_days': null,
  };

  const CustomRangePickCancelled();
}
