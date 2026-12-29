import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/person_meeting_attendance_analysis.dart';
import 'package:church_admin/src/features/data_analysis/presentation/widgets/person_meeting_attendance_card.dart';
import 'package:material_ui/material_ui.dart';

class PersonAttendanceAnalysisView extends StatelessWidget {
  final String personId;
  final List<PersonMeetingAttendanceAnalysis> analyses;
  final DateTimeRange range;
  final bool showTime;

  const PersonAttendanceAnalysisView({
    required this.personId,
    required this.analyses,
    required this.range,
    this.showTime = true,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    if (analyses.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Center(
          child: Text(
            Translations.of(context).dataAnalysis.personView.noMeetings,
          ),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final analysis in analyses) ...[
          const Divider(),
          PersonMeetingAttendanceCard(
            personId: personId,
            analysis: analysis,
            range: range,
            showTime: showTime,
          ),
        ],
      ],
    );
  }
}
