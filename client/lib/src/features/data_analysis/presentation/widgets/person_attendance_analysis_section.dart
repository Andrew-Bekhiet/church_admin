import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/features/data_analysis/application/person_attendance_analysis_cubit.dart';
import 'package:church_admin/src/features/data_analysis/application/person_attendance_analysis_state.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/person_analysis_options.dart';
import 'package:church_admin/src/features/data_analysis/presentation/widgets/attendance_analysis_error_view.dart';
import 'package:church_admin/src/features/data_analysis/presentation/widgets/person_attendance_analysis_view.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class PersonAttendanceAnalysisSection extends ConsumerWidget {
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
  Widget build(BuildContext context, WidgetRef ref) {
    return BlocProvider(
      create: (_) => PersonAttendanceAnalysisCubit(
        personId: personId,
        options: options,
        asServant: asServant,
        dao: ref.read(databaseServiceProvider).meetings,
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
                PersonAttendanceAnalysisEmpty() => Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 24,
                    horizontal: 16,
                  ),
                  child: Center(
                    child: Text(
                      Translations.of(context)
                          .dataAnalysis
                          .personSection
                          .noMeetingsSelected,
                    ),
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
