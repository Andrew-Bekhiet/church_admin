import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

class AttendanceReadOnlyCommunionMark extends StatelessWidget {
  final bool? tookCommunionOrNullWhileLoading;

  const AttendanceReadOnlyCommunionMark({
    required this.tookCommunionOrNullWhileLoading,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final iconColor = ColorScheme.of(context).primary;

    return switch (tookCommunionOrNullWhileLoading) {
      null => const SizedBox(width: AttendanceLabelledToggle.totalWidth),

      true => AttendanceReadOnlyMark(
        iconWhenMarked: const KodasChaliceIcon(filled: true),
        iconColor: iconColor,
        label: 'تناول',
        semanticsLabel: 'تناول',
      ),

      false => AttendanceReadOnlyMark(
        iconWhenMarked: null,
        iconColor: iconColor,
        label: '',
        semanticsLabel: 'لم يُسجَّل تناول',
      ),
    };
  }
}
