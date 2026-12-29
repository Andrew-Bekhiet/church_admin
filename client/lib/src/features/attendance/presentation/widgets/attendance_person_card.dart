import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/attendance/domain/models/meeting_roster_entry.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/attendance_person_track_record_line.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/image_object_widget.dart';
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

  static const double kCardExtent = 78;

  final MeetingRosterEntry entry;
  final VoidCallback onTap;
  final String? onTapHint;
  final VoidCallback onLongPress;
  final Widget trailing;
  final bool removeEndPadding;

  const AttendancePersonCard({
    required this.entry,
    required this.onTap,
    required this.onTapHint,
    required this.onLongPress,
    required this.trailing,
    this.removeEndPadding = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final minTileHeight =
        kCardExtent - _cardMargin.vertical - _contentPadding.vertical;

    return Card(
      margin: _cardMargin.copyWith(end: removeEndPadding ? 0 : null),
      clipBehavior: Clip.antiAlias,
      elevation: 0,
      color: ColorScheme.of(context).surfaceContainerLow,
      child: Semantics(
        onTapHint: onTapHint,
        child: ListTile(
          minTileHeight: minTileHeight,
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
          subtitle: AttendancePersonTrackRecordLine(
            analysis: entry.personAttendanceAnalysis,
            staleWeeks: _staleWeeks,
          ),
          trailing: trailing,
        ),
      ),
    );
  }
}

abstract final class AttendancePersonCardKeys extends WidgetKeys {
  static Key entry(String personId, {required bool asServant}) =>
      ValueKey((AttendancePersonCardKeys, #entry, personId, asServant));

  static Key communionFor(String personId) =>
      ValueKey((AttendancePersonCardKeys, #communionFor, personId));
}
