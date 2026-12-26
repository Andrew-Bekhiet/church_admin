import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

class AttendanceViewOnlyCommunionMark extends StatelessWidget {
  final bool? tookCommunion;

  const AttendanceViewOnlyCommunionMark({
    required this.tookCommunion,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return switch (tookCommunion) {
      null => const SizedBox(width: AttendanceLabelledToggle.totalWidth),

      final tookCommunion => AttendanceViewOnlyMark(
        isMarked: tookCommunion,
        markedIcon: const KodasChaliceIcon(filled: true),
        iconColor: ColorScheme.of(context).primary,
        label: tookCommunion ? 'تناول' : '',
        semanticsLabel: tookCommunion ? 'تناول' : 'لم يُسجَّل تناول',
      ),
    };
  }
}
