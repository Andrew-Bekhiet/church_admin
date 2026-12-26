import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class MeetingsBarHeader extends StatelessWidget {
  static const double _oneRowWidthAtDefaultTextSize = 300;
  static const VerticalDivider _divider = VerticalDivider(
    width: 1,
    indent: 12,
    endIndent: 12,
  );

  final Meeting? attendanceMeeting;
  final int activeCount;
  final bool showsMeetings;
  final bool isExpanded;
  final Animation<double> expansion;
  final bool Function(Meeting meeting) mayRecordAttendanceOf;
  final ValueChanged<Meeting> onOpenAttendance;
  final VoidCallback onOpenStatistics;
  final VoidCallback? onToggleMeetings;

  const MeetingsBarHeader({
    required this.attendanceMeeting,
    required this.activeCount,
    required this.showsMeetings,
    required this.isExpanded,
    required this.expansion,
    required this.mayRecordAttendanceOf,
    required this.onOpenAttendance,
    required this.onOpenStatistics,
    required this.onToggleMeetings,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final attendanceMeeting = this.attendanceMeeting;
    final layout = attendanceMeeting == null
        ? MeetingsBarPartLayout.iconBesideLabel
        : MeetingsBarPartLayout.iconAboveLabel;
    final statistics = MeetingsBarPart(
      key: MeetingsBarHeaderKeys.statistics,
      layout: layout,
      icon: const Icon(Symbols.query_stats),
      label: 'الاحصائيات',
      onTap: onOpenStatistics,
    );
    final meetings = showsMeetings
        ? Semantics(
            expanded: isExpanded,
            child: MeetingsBarPart(
              key: MeetingsBarHeaderKeys.meetings,
              layout: layout,
              icon: RotationTransition(
                turns: expansion.drive(Tween(begin: 0, end: 0.5)),
                child: const Icon(Symbols.expand_more),
              ),
              label: activeCount == 0
                  ? 'الاجتماعات'
                  : 'الاجتماعات (${activeCount.inArabicDigits})',
              onTap: onToggleMeetings,
            ),
          )
        : null;

    if (attendanceMeeting == null) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(child: statistics),
          if (meetings != null) Flexible(child: meetings),
        ],
      );
    }

    final attendanceButton = MeetingsBarAttendanceButton(
      key: MeetingsBarHeaderKeys.recordAttendance,
      meeting: attendanceMeeting,
      mayRecord: mayRecordAttendanceOf(attendanceMeeting),
      onTap: () => onOpenAttendance(attendanceMeeting),
    );

    final labelSize =
        TextTheme.of(context).labelMedium?.fontSize ?? kDefaultFontSize;
    final labelEnlargement =
        MediaQuery.textScalerOf(context).scale(labelSize) / labelSize;

    return LayoutBuilder(
      builder: (context, constraints) {
        final fitsOneRow =
            constraints.maxWidth >=
            _oneRowWidthAtDefaultTextSize * labelEnlargement;

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!fitsOneRow) attendanceButton,
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (fitsOneRow) ...[
                    Expanded(child: attendanceButton),
                    statistics,
                    if (meetings != null) ...[_divider, meetings],
                  ] else ...[
                    Expanded(child: statistics),
                    if (meetings != null) ...[
                      _divider,
                      Expanded(child: meetings),
                    ],
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

abstract final class MeetingsBarHeaderKeys extends WidgetKeys {
  static const Key recordAttendance = ValueKey((
    MeetingsBarHeaderKeys,
    #recordAttendance,
  ));
  static const Key statistics = ValueKey((MeetingsBarHeaderKeys, #statistics));
  static const Key meetings = ValueKey((MeetingsBarHeaderKeys, #meetings));
}
