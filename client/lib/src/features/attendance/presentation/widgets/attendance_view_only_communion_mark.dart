import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/attendance_labelled_toggle.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/attendance_view_only_mark.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/kodas_chalice_icon.dart';
import 'package:material_ui/material_ui.dart';

class AttendanceViewOnlyCommunionMark extends StatelessWidget {
  final bool? tookCommunion;

  const AttendanceViewOnlyCommunionMark({
    required this.tookCommunion,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).attendance.communionMark;

    return switch (tookCommunion) {
      null => const SizedBox(width: AttendanceLabelledToggle.totalWidth),

      final tookCommunion => AttendanceViewOnlyMark(
        isMarked: tookCommunion,
        markedIcon: const KodasChaliceIcon(filled: true),
        iconColor: ColorScheme.of(context).primary,
        label: tookCommunion ? texts.taken : '',
        semanticsLabel: tookCommunion ? texts.taken : texts.notRecorded,
      ),
    };
  }
}
