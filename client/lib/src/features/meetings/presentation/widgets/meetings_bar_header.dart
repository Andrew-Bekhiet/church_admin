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

  final Meeting? meetingToRecord;
  final int activeCount;
  final bool showsMeetings;
  final bool isExpanded;
  final Animation<double> expansion;
  final bool Function(Meeting meeting) mayRecordAttendanceOf;
  final ValueChanged<Meeting> onRecordAttendance;
  final VoidCallback onOpenStatistics;
  final VoidCallback? onToggleMeetings;

  const MeetingsBarHeader({
    required this.meetingToRecord,
    required this.activeCount,
    required this.showsMeetings,
    required this.isExpanded,
    required this.expansion,
    required this.mayRecordAttendanceOf,
    required this.onRecordAttendance,
    required this.onOpenStatistics,
    required this.onToggleMeetings,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final meetingToRecord = this.meetingToRecord;
    final layout = meetingToRecord == null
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

    if (meetingToRecord == null) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(child: statistics),
          if (meetings != null) Flexible(child: meetings),
        ],
      );
    }

    final recordAttendance = MeetingsBarRecordButton(
      key: MeetingsBarHeaderKeys.recordAttendance,
      meeting: meetingToRecord,
      mayRecord: mayRecordAttendanceOf(meetingToRecord),
      onTap: () => onRecordAttendance(meetingToRecord),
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
            if (!fitsOneRow) recordAttendance,
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (fitsOneRow) ...[
                    Expanded(child: recordAttendance),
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
