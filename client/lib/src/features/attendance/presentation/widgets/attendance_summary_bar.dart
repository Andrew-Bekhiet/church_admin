import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/attendance/application/attendance_presence_filter.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/attendance_summary_segment.dart';
import 'package:material_ui/material_ui.dart';

const double kAttendanceSummaryHeight = 48;

class AttendanceSummaryBar extends StatelessWidget {
  final int? presentCount;
  final int? absentCount;
  final int totalCount;
  final AttendancePresenceFilter filter;
  final ValueChanged<AttendancePresenceFilter> onFilterTapped;

  const AttendanceSummaryBar({
    required this.presentCount,
    required this.absentCount,
    required this.totalCount,
    required this.filter,
    required this.onFilterTapped,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final dividerColor = Theme.of(context).colorScheme.outlineVariant;

    return SliverAppBar(
      pinned: true,
      automaticallyImplyLeading: false,
      toolbarHeight: kAttendanceSummaryHeight,
      titleSpacing: 0,
      title: RepaintBoundary(
        child: SizedBox(
          height: kAttendanceSummaryHeight,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Expanded(
                child: AttendanceSummarySegment(
                  key: AttendanceSummaryBarKeys.segmentFor(
                    AttendancePresenceFilter.present,
                  ),
                  label: Translations.of(context).attendance
                      .presence(filter: .present),
                  count: presentCount,
                  selected: filter == AttendancePresenceFilter.present,
                  onTap: () => onFilterTapped(AttendancePresenceFilter.present),
                ),
              ),
              VerticalDivider(
                width: 1,
                indent: 8,
                endIndent: 8,
                color: dividerColor,
              ),
              Expanded(
                child: AttendanceSummarySegment(
                  key: AttendanceSummaryBarKeys.segmentFor(
                    AttendancePresenceFilter.absent,
                  ),
                  label: Translations.of(context).attendance
                      .presence(filter: .absent),
                  count: absentCount,
                  selected: filter == AttendancePresenceFilter.absent,
                  onTap: () => onFilterTapped(AttendancePresenceFilter.absent),
                ),
              ),
              VerticalDivider(
                width: 1,
                indent: 8,
                endIndent: 8,
                color: dividerColor,
              ),
              Expanded(
                child: AttendanceSummarySegment(
                  key: AttendanceSummaryBarKeys.segmentFor(
                    AttendancePresenceFilter.all,
                  ),
                  label: Translations.of(context).attendance
                      .presence(filter: .all),
                  count: totalCount,
                  selected: filter == AttendancePresenceFilter.all,
                  onTap: () => onFilterTapped(AttendancePresenceFilter.all),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

abstract final class AttendanceSummaryBarKeys extends WidgetKeys {
  static Key segmentFor(AttendancePresenceFilter filter) =>
      ValueKey((AttendanceSummaryBarKeys, #segmentFor, filter));
}
