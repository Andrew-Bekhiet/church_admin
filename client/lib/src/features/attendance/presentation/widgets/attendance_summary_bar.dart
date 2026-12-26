import 'package:church_admin/church_admin.dart';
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
                  label: AttendancePresenceFilter.present.label,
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
                  label: AttendancePresenceFilter.absent.label,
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
                  label: AttendancePresenceFilter.all.label,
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
