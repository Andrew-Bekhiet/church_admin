import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class AttendanceOverflowMenu extends StatelessWidget {
  static const String startOldDayEditingLabel = 'تعديل حضور هذا اليوم';

  static const List<int> _streakWindowOptions = [30, 60, 90];

  final VoidCallback openAnalysis;
  final AttendanceSorting sorting;
  final AttendanceGrouping grouping;
  final int streakWindowDays;
  final AttendanceRecordingMode mode;
  final ValueChanged<bool> onOldDayEditingChanged;
  final ValueChanged<AttendanceSorting> onSortChanged;
  final ValueChanged<AttendanceGrouping> onGroupingChanged;
  final ValueChanged<int> onStreakWindowChanged;

  const AttendanceOverflowMenu({
    required this.openAnalysis,
    required this.sorting,
    required this.grouping,
    required this.streakWindowDays,
    required this.mode,
    required this.onOldDayEditingChanged,
    required this.onSortChanged,
    required this.onGroupingChanged,
    required this.onStreakWindowChanged,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<void>(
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
                  isEditingOldDay ? 'إنهاء التعديل' : startOldDayEditingLabel,
                ),
              ),
            ),
            const PopupMenuDivider(),
          ],
          if (mode != AttendanceRecordingMode.withoutRight)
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
                title: const Text('تسجيل التناول'),
                subtitle: mode.canRecordAttendance
                    ? const Text('بجانب الحضور لهذا الاجتماع')
                    : Text(
                        'اختر «$startOldDayEditingLabel» أولًا لتغييره',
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
              title: const Text('تقسيم حسب السنة الدراسية'),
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
              'ترتيب حسب',
              style: TextTheme.of(context).labelMedium,
            ),
          ),
          AttendanceSortingMenuItem<AttendanceSortingByName>(
            title: 'الاسم',
            icon: Symbols.person,
            currentSorting: sorting,
            onChanged: onSortChanged,
            value: AttendanceSorting.byName(),
          ),
          AttendanceSortingMenuItem<AttendanceSortingByTime>(
            title: 'وقت الحضور',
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
                'الحضور المستمر',
              _ => 'الغياب المستمر',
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
            title: 'آخر وقت حضور',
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
              'فترة المواظبة وتاريخ آخر الحضور',
              style: TextTheme.of(context).labelMedium,
            ),
          ),
          for (final days in _streakWindowOptions)
            PopupMenuItem(
              onTap: () => onStreakWindowChanged(days),
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Symbols.date_range),
                title: Text('$days يوم'),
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
            child: const ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Symbols.query_stats),
              title: Text('احصائيات الحضور'),
            ),
          ),
        ];
      },
    );
  }
}

abstract final class AttendanceOverflowMenuKeys extends WidgetKeys {
  static const Key communionSetting = ValueKey((
    AttendanceOverflowMenuKeys,
    #communionSetting,
  ));
  static const Key oldDayEditing = ValueKey((
    AttendanceOverflowMenuKeys,
    #oldDayEditing,
  ));
}
