import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/date_time_range_preset.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/person_analysis_section.dart';
import 'package:church_admin/src/features/data_analysis/presentation/widgets/attendance_analysis_scaffold.dart';
import 'package:church_admin/src/features/data_analysis/presentation/widgets/person_attendance_analysis_section.dart';
import 'package:church_admin/src/features/data_analysis/presentation/widgets/person_history_charts_view.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:material_ui/material_ui.dart';

class PersonAnalysisScreen extends StatelessWidget {
  final Person person;

  const PersonAnalysisScreen({required this.person, super.key});

  @override
  Widget build(BuildContext context) {
    return AttendanceAnalysisScaffold(
      title: Translations.of(context).dataAnalysis.personScreen
          .title(name: person.name),
      personId: person.id,
      initialRangePreset: PastQuarterDateTimeRangePreset(),
      sections: PersonAnalysisSection.values,
      bodyBuilder: (_, options, refreshTick) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PersonAttendanceAnalysisSection(
            key: ValueKey(('attendance', person.id, options, refreshTick)),
            personId: person.id,
            options: options,
          ),
          PersonHistoryChartsView(
            key: ValueKey(('history', person.id, options, refreshTick)),
            person: person,
            options: options,
          ),
        ],
      ),
    );
  }
}
