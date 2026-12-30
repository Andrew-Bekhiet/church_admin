import 'dart:async';

import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/attendance/application/attendance_grouping.dart';
import 'package:church_admin/src/features/attendance/application/attendance_sorting.dart';
import 'package:church_admin/src/features/attendance/application/record_kodas_cubit.dart';
import 'package:church_admin/src/features/attendance/application/sorting_direction.dart';
import 'package:church_admin/src/features/attendance/domain/models/attendance_recording_mode.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/attendance_sorting_menu_item.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/kodas_chalice_icon.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class AttendanceOverflowMenu extends StatelessWidget {
  static const List<int> _streakWindowOptions = [30, 60, 90];

  final VoidCallback openAnalysis;

  /// Null when the servant may not export this meeting.
  final VoidCallback? openExport;
  final AttendanceSorting sorting;
  final AttendanceGrouping grouping;
  final int streakWindowDays;
  final AttendanceRecordingMode mode;
  final ValueChanged<bool> onOldDayEditingChanged;
  final bool canChangeKodasVisibility;
  final ValueChanged<AttendanceSorting> onSortChanged;
  final ValueChanged<AttendanceGrouping> onGroupingChanged;
  final ValueChanged<int> onStreakWindowChanged;

  const AttendanceOverflowMenu({
    required this.openAnalysis,
    required this.openExport,
    required this.sorting,
    required this.grouping,
    required this.streakWindowDays,
    required this.mode,
    required this.onOldDayEditingChanged,
    required this.canChangeKodasVisibility,
    required this.onSortChanged,
    required this.onGroupingChanged,
    required this.onStreakWindowChanged,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).attendance;

    return PopupMenuButton<void>(
      key: AttendanceOverflowMenuKeys.self,
      style: const ButtonStyle(tapTargetSize: MaterialTapTargetSize.shrinkWrap),
      borderRadius: BorderRadius.circular(12),
      icon: const Icon(Symbols.more_vert),
      itemBuilder: (context) {
        final kodasState = context.read<RecordKodasCubit>().state;
        final isEditingOldDay = mode == AttendanceRecordingMode.editingOldDay;

        return [
          if (mode.offersOldDayEditing) ...[
            PopupMenuItem(
              key: AttendanceOverflowMenuKeys.oldDayEditing,
              onTap: () => onOldDayEditingChanged(!isEditingOldDay),
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  isEditingOldDay ? Symbols.edit_off : Symbols.edit,
                ),
                title: Text(
                  isEditingOldDay
                      ? texts.overflowMenu.endOldDayEditing
                      : texts.overflowMenu.startOldDayEditing,
                ),
              ),
            ),
            const PopupMenuDivider(),
          ],
          if (canChangeKodasVisibility &&
              mode != AttendanceRecordingMode.withoutRight)
            PopupMenuItem(
              key: AttendanceOverflowMenuKeys.communionSetting,
              enabled: mode.canRecordAttendance,
              onTap: () => unawaited(
                context.read<RecordKodasCubit>().changeVisibility(
                  visible: !kodasState.isVisible,
                ),
              ),
              child: ListTile(
                enabled: mode.canRecordAttendance,
                contentPadding: EdgeInsets.zero,
                leading: const KodasChaliceIcon(),
                title: Text(texts.overflowMenu.recordCommunion),
                subtitle: mode.canRecordAttendance
                    ? Text(texts.overflowMenu.recordCommunionHint)
                    : Text(
                        texts.overflowMenu.recordCommunionNeedsEditing,
                        style: TextStyle(
                          color: ColorScheme.of(context).onSurfaceVariant,
                        ),
                      ),
                trailing: Visibility(
                  visible: kodasState.isVisible,
                  maintainAnimation: true,
                  maintainSize: true,
                  maintainState: true,
                  child: const Icon(Symbols.check),
                ),
              ),
            ),
          PopupMenuItem(
            onTap: () => onGroupingChanged(grouping.toggled),
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Symbols.school),
              title: Text(texts.overflowMenu.groupByStudyYear),
              trailing: Visibility(
                visible: grouping == AttendanceGrouping.studyYear,
                maintainAnimation: true,
                maintainSize: true,
                maintainState: true,
                child: const Icon(Symbols.check),
              ),
            ),
          ),
          const PopupMenuDivider(),
          PopupMenuItem(
            height: kMinInteractiveDimension / 2,
            enabled: false,
            child: Text(
              texts.overflowMenu.sortBy,
              style: TextTheme.of(context).labelMedium,
            ),
          ),
          AttendanceSortingMenuItem<AttendanceSortingByName>(
            title: texts.overflowMenu.sortByName,
            icon: Symbols.person,
            currentSorting: sorting,
            onChanged: onSortChanged,
            value: AttendanceSorting.byName(),
          ),
          AttendanceSortingMenuItem<AttendanceSortingByTime>(
            title: texts.overflowMenu.sortByTime,
            icon: Symbols.access_time,
            currentSorting: sorting,
            onChanged: onSortChanged,
            value: AttendanceSorting.byAttendanceTime(),
          ),
          AttendanceSortingMenuItem<AttendanceSortingByStreak>(
            title: switch (sorting) {
              AttendanceSortingByStreak(
                direction: SortingDirection.descending,
              ) =>
                texts.overflowMenu.sortByStreak,
              _ => texts.overflowMenu.sortByAbsenceStreak,
            },
            icon: switch (sorting) {
              AttendanceSortingByStreak(
                direction: SortingDirection.descending,
              ) =>
                Symbols.local_fire_department,
              _ => Symbols.error,
            },
            currentSorting: sorting,
            onChanged: onSortChanged,
            value: AttendanceSorting.byAttendanceStreak(),
          ),
          AttendanceSortingMenuItem<AttendanceSortingByLastAttendanceTime>(
            title: texts.overflowMenu.sortByLastAttendance,
            icon: Symbols.history,
            currentSorting: sorting,
            onChanged: onSortChanged,
            value: AttendanceSorting.byLastAttendanceTime(),
          ),
          const PopupMenuDivider(),
          PopupMenuItem(
            height: kMinInteractiveDimension / 2,
            enabled: false,
            child: Text(
              texts.overflowMenu.streakWindow,
              style: TextTheme.of(context).labelMedium,
            ),
          ),
          for (final days in _streakWindowOptions)
            PopupMenuItem(
              onTap: () => onStreakWindowChanged(days),
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Symbols.date_range),
                title: Text(texts.overflowMenu.days(days: days)),
                trailing: Visibility(
                  visible: streakWindowDays == days,
                  maintainAnimation: true,
                  maintainSize: true,
                  maintainState: true,
                  child: const Icon(Symbols.check),
                ),
              ),
            ),
          const PopupMenuDivider(),
          PopupMenuItem(
            onTap: openAnalysis,
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Symbols.query_stats),
              title: Text(texts.overflowMenu.analysis),
            ),
          ),
          if (openExport case final openExport?)
            PopupMenuItem(
              key: AttendanceOverflowMenuKeys.export,
              onTap: openExport,
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Symbols.upload_file),
                title: Text(texts.overflowMenu.exportAttendance),
              ),
            ),
        ];
      },
    );
  }
}

abstract final class AttendanceOverflowMenuKeys extends WidgetKeys {
  static const Key self = ValueKey((AttendanceOverflowMenuKeys, #self));
  static const Key communionSetting = ValueKey((
    AttendanceOverflowMenuKeys,
    #communionSetting,
  ));
  static const Key oldDayEditing = ValueKey((
    AttendanceOverflowMenuKeys,
    #oldDayEditing,
  ));
  static const Key export = ValueKey((AttendanceOverflowMenuKeys, #export));
}
