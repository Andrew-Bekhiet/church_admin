import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

class AttendanceViewOnlyCommunionMark extends StatelessWidget {
  final bool? tookCommunionOrNullWhileLoading;

  const AttendanceViewOnlyCommunionMark({
    required this.tookCommunionOrNullWhileLoading,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final iconColor = ColorScheme.of(context).primary;

    return switch (tookCommunionOrNullWhileLoading) {
      null => const SizedBox(width: AttendanceLabelledToggle.totalWidth),

      true => AttendanceViewOnlyMark(
        iconWhenMarked: const KodasChaliceIcon(filled: true),
        iconColor: iconColor,
        label: 'تناول',
        semanticsLabel: 'تناول',
      ),

      false => AttendanceViewOnlyMark(
        iconWhenMarked: null,
        iconColor: iconColor,
        label: '',
        semanticsLabel: 'لم يُسجَّل تناول',
      ),
    };
  }
}
