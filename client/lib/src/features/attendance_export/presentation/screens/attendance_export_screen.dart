import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/features/attendance_export/application/attendance_export_cubit.dart';
import 'package:church_admin/src/features/attendance_export/application/attendance_export_state.dart';
import 'package:church_admin/src/features/attendance_export/domain/models/attendance_export_options.dart';
import 'package:church_admin/src/features/attendance_export/presentation/screens/attendance_export_completed_view.dart';
import 'package:church_admin/src/features/attendance_export/presentation/screens/attendance_export_failed_view.dart';
import 'package:church_admin/src/features/attendance_export/presentation/screens/attendance_export_options_view.dart';
import 'package:church_admin/src/features/data_export/application/export_operations_storage.dart';
import 'package:church_admin/src/features/data_export/presentation/widgets/export_in_progress_body.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class AttendanceExportScreen extends ConsumerWidget {
  final Meeting meeting;
  final AttendanceExportOptions initialOptions;

  const AttendanceExportScreen({
    required this.meeting,
    required this.initialOptions,
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return BlocProvider(
      create: (_) {
        final authBloc = ref.read(authBlocProvider);

        return AttendanceExportCubit(
          meeting: meeting,
          initialOptions: initialOptions,
          readCurrentUser: () => authBloc.currentUserData,
          meetingsDao: ref.read(databaseServiceProvider).meetings,
          functionsService: ref.read(functionsServiceProvider),
          exportOperationsStorage: ref.read(ExportOperationsStorage.provider),
          shareService: ref.read(shareServiceProvider),
          connectivityService: ref.read(connectivityServiceProvider),
          analyticsService: AnalyticsService.I,
          loggingService: LoggingService.I,
        );
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(Translations.of(context).attendanceExport.screen.title),
        ),
        body: BlocBuilder<AttendanceExportCubit, AttendanceExportState>(
          builder: (_, state) => switch (state) {
            AttendanceExportChoosing() => AttendanceExportOptionsView(
              state: state,
            ),
            AttendanceExportInProgress(:final downloadProgress) =>
              ExportInProgressBody(progress: downloadProgress),
            AttendanceExportCompleted() => AttendanceExportCompletedView(
              state: state,
            ),
            AttendanceExportFailed(:final failure) =>
              AttendanceExportFailedView(failure: failure),
          },
        ),
      ),
    );
  }
}
