import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/attendance/domain/models/attendance_roster_audience_view.dart';
import 'package:material_ui/material_ui.dart';

class AttendanceAudienceToggle extends StatelessWidget {
  final AttendanceRosterAudienceView view;
  final VoidCallback onToggle;

  const AttendanceAudienceToggle({
    required this.view,
    required this.onToggle,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SegmentedButton<AttendanceRosterAudienceView>(
      segments: [
        ButtonSegment(
          value: AttendanceRosterAudienceView.persons,
          label: Text(
            Translations.of(context).attendance.audience(audience: .persons),
          ),
        ),
        ButtonSegment(
          value: AttendanceRosterAudienceView.servants,
          label: Text(
            Translations.of(context).attendance.audience(audience: .servants),
          ),
        ),
      ],
      selected: {view},
      onSelectionChanged: (_) => onToggle(),
      showSelectedIcon: false,
      style: SegmentedButton.styleFrom(
        side: const BorderSide(),
        selectedBackgroundColor: colorScheme.surfaceContainerLow,
        selectedForegroundColor: colorScheme.surfaceTint,
        backgroundColor: colorScheme.surfaceContainerLow,
        foregroundColor: colorScheme.onSurface,
        visualDensity: VisualDensity.compact,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    );
  }
}
