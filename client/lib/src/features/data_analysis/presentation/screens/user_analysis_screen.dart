import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/date_time_range_preset.dart';
import 'package:church_admin/src/features/data_analysis/presentation/widgets/attendance_analysis_scaffold.dart';
import 'package:church_admin/src/features/data_analysis/presentation/widgets/person_attendance_analysis_section.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:material_ui/material_ui.dart';

class UserAnalysisScreen extends StatelessWidget {
  final User user;

  const UserAnalysisScreen({required this.user, super.key});

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).dataAnalysis;
    final personId = user.person?.id;

    return AttendanceAnalysisScaffold(
      title: texts.userScreen.title(name: user.name),
      personId: personId,
      asServant: true,
      initialRangePreset: PastQuarterDateTimeRangePreset(),
      sections: const [],
      bodyBuilder: (_, options, refreshTick) {
        if (personId == null) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Center(child: Text(texts.userScreen.noPerson)),
          );
        }

        return PersonAttendanceAnalysisSection(
          key: ValueKey((personId, options, refreshTick)),
          personId: personId,
          options: options,
          asServant: true,
        );
      },
    );
  }
}
