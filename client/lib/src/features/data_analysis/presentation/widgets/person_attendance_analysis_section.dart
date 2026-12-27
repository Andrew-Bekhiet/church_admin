import 'package:church_admin/src/core/services/database_service.dart';
import 'package:church_admin/src/features/data_analysis/application/person_attendance_analysis_cubit.dart';
import 'package:church_admin/src/features/data_analysis/application/person_attendance_analysis_state.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/person_analysis_options.dart';
import 'package:church_admin/src/features/data_analysis/presentation/widgets/attendance_analysis_error_view.dart';
import 'package:church_admin/src/features/data_analysis/presentation/widgets/person_attendance_analysis_view.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class PersonAttendanceAnalysisSection extends StatelessWidget {
  final String personId;
  final PersonAnalysisOptions options;
  final bool? asServant;
  final bool showTime;

  const PersonAttendanceAnalysisSection({
    required this.personId,
    required this.options,
    this.showTime = true,
    this.asServant,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PersonAttendanceAnalysisCubit(
        personId: personId,
        options: options,
        asServant: asServant,
        dao: DatabaseService.I.meetings,
      ),
      child:
          BlocBuilder<
            PersonAttendanceAnalysisCubit,
            PersonAttendanceAnalysisState
          >(
            builder: (context, state) {
              return switch (state) {
                PersonAttendanceAnalysisLoading() => const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: CircularProgressIndicator()),
                ),
                PersonAttendanceAnalysisEmpty() => const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                  child: Center(
                    child: Text('لم يتم اختيار اجتماعات للتحليل'),
                  ),
                ),
                PersonAttendanceAnalysisError(:final error) =>
                  AttendanceAnalysisErrorView(
                    error: error,
                    onRetry: () =>
                        context.read<PersonAttendanceAnalysisCubit>().load(
                          options,
                        ),
                  ),
                PersonAttendanceAnalysisLoaded(:final analyses) =>
                  PersonAttendanceAnalysisView(
                    personId: personId,
                    analyses: analyses,
                    range: options.dateRange,
                    showTime: showTime,
                  ),
              };
            },
          ),
    );
  }
}
