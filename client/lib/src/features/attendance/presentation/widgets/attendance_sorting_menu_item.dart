import 'package:church_admin/src/features/attendance/application/attendance_sorting.dart';
import 'package:church_admin/src/features/attendance/application/sorting_direction.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class AttendanceSortingMenuItem<T extends AttendanceSorting>
    extends PopupMenuItem<AttendanceSorting> {
  final String title;
  final IconData icon;
  final ValueChanged<AttendanceSorting> onChanged;
  final AttendanceSorting currentSorting;

  AttendanceSortingMenuItem({
    required this.title,
    required this.icon,
    required this.currentSorting,
    required this.onChanged,
    required AttendanceSorting super.value,
    super.key,
  }) : super(
         onTap: () => currentSorting is T
             ? onChanged(currentSorting.withReversedDirection())
             : onChanged(value),
         child: ListTile(
           contentPadding: EdgeInsets.zero,
           leading: Icon(icon),
           title: Text(title),
           trailing: Visibility(
             visible: currentSorting is T,
             maintainAnimation: true,
             maintainSize: true,
             maintainState: true,
             child: AnimatedRotation(
               duration: Durations.medium1,
               turns: currentSorting.direction == SortingDirection.ascending
                   ? 0
                   : 0.5,
               child: const Icon(Symbols.arrow_upward_rounded),
             ),
           ),
         ),
       );
}
