import 'package:church_admin/church_admin.dart';
import 'package:church_admin/src/features/attendance_export/presentation/screens/attendance_export_completed_view.dart';
import 'package:church_admin/src/features/attendance_export/presentation/screens/attendance_export_failed_view.dart';
import 'package:church_admin/src/features/attendance_export/presentation/screens/attendance_export_options_view.dart';
import 'package:church_admin/src/features/data_export/presentation/widgets/export_in_progress_body.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class AttendanceExportScreen extends StatelessWidget {
  final Meeting meeting;
  final AttendanceExportOptions initialOptions;

  const AttendanceExportScreen({
    required this.meeting,
    required this.initialOptions,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AttendanceExportCubit(
        meeting: meeting,
        initialOptions: initialOptions,
        readCurrentUser: () => AuthBloc.I.currentUserData,
      ),
      child: Scaffold(
        appBar: AppBar(title: const Text('تصدير الحضور')),
        body: BlocBuilder<AttendanceExportCubit, AttendanceExportState>(
          builder: (context, state) => switch (state) {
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
