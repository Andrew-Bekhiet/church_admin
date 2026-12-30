import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/attendance/domain/models/meeting_roster_entry.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/attendance_person_track_record_line.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/image_object_widget.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class AttendancePersonCard extends StatelessWidget {
  static const int _staleWeeks = 3;

  static const double _cardVerticalMargin = 1.5;
  static const double _cardVerticalPadding = 6;
  static const EdgeInsetsDirectional _cardMargin =
      EdgeInsetsDirectional.symmetric(
        horizontal: 8,
        vertical: _cardVerticalMargin,
      );
  static const EdgeInsets _contentPadding = EdgeInsets.symmetric(
    horizontal: 12,
    vertical: _cardVerticalPadding,
  );

  static const double _threeLinesHeight = 61;

  static const double kCardExtent = 78;

  final MeetingRosterEntry entry;
  final VoidCallback onTap;
  final String? onTapHint;
  final VoidCallback onLongPress;
  final Widget trailing;
  final bool removeEndPadding;

  /// Drawn only where the text size lets a third line fit in [kCardExtent], and
  /// always read out.
  final String? severalServedStudyYearsLabel;

  const AttendancePersonCard({
    required this.entry,
    required this.onTap,
    required this.onTapHint,
    required this.onLongPress,
    required this.trailing,
    this.removeEndPadding = false,
    this.severalServedStudyYearsLabel,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    final minTileHeight =
        kCardExtent - _cardMargin.vertical - _contentPadding.vertical;
    final thirdLineFits =
        MediaQuery.textScalerOf(context).scale(1) * _threeLinesHeight <=
        minTileHeight;
    final thirdLine = thirdLineFits ? severalServedStudyYearsLabel : null;

    return Card(
      margin: _cardMargin.copyWith(end: removeEndPadding ? 0 : null),
      clipBehavior: Clip.antiAlias,
      elevation: 0,
      color: colorScheme.surfaceContainerLow,
      child: Semantics(
        onTapHint: onTapHint,
        child: ListTile(
          minTileHeight: minTileHeight,
          minVerticalPadding: thirdLine == null ? null : 0,
          contentPadding: _contentPadding,
          onTap: onTap,
          onLongPress: onLongPress,
          leading: ImageObjectWidget(entry.person, size: 44),
          horizontalTitleGap: 10,
          title: Text(
            entry.person.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                label: thirdLineFits ? null : severalServedStudyYearsLabel,
                child: AttendancePersonTrackRecordLine(
                  analysis: entry.personAttendanceAnalysis,
                  staleWeeks: _staleWeeks,
                ),
              ),
              if (thirdLine != null)
                Row(
                  key: AttendancePersonCardKeys.severalServedStudyYears,
                  spacing: 4,
                  children: [
                    Icon(
                      Symbols.school,
                      size: 15,
                      color: colorScheme.onSurfaceVariant,
                    ),
                    Expanded(
                      child: Text(
                        thirdLine,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextTheme.of(context).bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
          trailing: trailing,
        ),
      ),
    );
  }
}

abstract final class AttendancePersonCardKeys extends WidgetKeys {
  static const Key attendanceToggle = ValueKey((
    AttendancePersonCardKeys,
    #attendanceToggle,
  ));
  static const Key severalServedStudyYears = ValueKey((
    AttendancePersonCardKeys,
    #severalServedStudyYears,
  ));
  static Key entry(String personId, {required bool asServant}) =>
      ValueKey((AttendancePersonCardKeys, #entry, personId, asServant));

  static Key communionFor(String personId) =>
      ValueKey((AttendancePersonCardKeys, #communionFor, personId));
}
