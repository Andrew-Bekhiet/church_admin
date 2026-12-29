import 'dart:async';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/features/attendance/application/record_attendance_cubit.dart';
import 'package:church_admin/src/features/attendance/application/record_attendance_state.dart';
import 'package:church_admin/src/features/attendance/application/record_kodas_cubit.dart';
import 'package:church_admin/src/features/attendance/presentation/screens/body/record_attendance_loaded_view.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/attendance_search_bar.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/select_search_text_on_attendance_marked.dart';
import 'package:church_admin/src/features/fingerprint_attendance/application/fingerprint_last_sync_cubit.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class RecordAttendanceScreen extends ConsumerStatefulWidget {
  final Meeting meeting;

  const RecordAttendanceScreen({required this.meeting, super.key});

  @override
  ConsumerState<RecordAttendanceScreen> createState() =>
      _RecordAttendanceScreenState();
}

class _RecordAttendanceScreenState
    extends ConsumerState<RecordAttendanceScreen> {
  late final RecordAttendanceCubit _cubit = RecordAttendanceCubit(
    dao: ref.read(databaseServiceProvider).meetings,
    meeting: widget.meeting,
    authBloc: ref.read(authBlocProvider),
    analyticsService: AnalyticsService.I,
    loggingService: LoggingService.I,
  );
  late final RecordKodasCubit _kodasCubit = RecordKodasCubit(
    historyDao: ref.read(databaseServiceProvider).history,
    meetingsDao: ref.read(databaseServiceProvider).meetings,
    analyticsService: AnalyticsService.I,
    loggingService: LoggingService.I,
  );
  final TextEditingController _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _cubit),
        BlocProvider.value(value: _kodasCubit),
        BlocProvider(
          create: (_) => FingerprintLastSyncCubit(
            loggingService: LoggingService.I,
            fingerprintSyncStatus: ref
                .read(databaseServiceProvider)
                .fingerprintSyncStatus,
          ),
        ),
      ],
      child: SelectSearchTextOnAttendanceMarked(
        controller: _searchController,
        child: BlocListener<RecordAttendanceCubit, RecordAttendanceState>(
          listener: (_, state) {
            if (state is! RecordAttendanceLoaded) return;

            _kodasCubit.follow(
              meeting: state.meeting,
              day: state.selectedDate,
              mode: state.mode,
            );
          },
          child: Scaffold(
            extendBody: true,
            body: SafeArea(
              bottom: false,
              child: BlocBuilder<RecordAttendanceCubit, RecordAttendanceState>(
                builder: (_, state) => switch (state) {
                  RecordAttendanceLoading() => const Center(
                    child: CircularProgressIndicator(),
                  ),
                  RecordAttendanceLoaded() => RecordAttendanceLoadedView(
                    state: state,
                  ),
                },
              ),
            ),
            bottomNavigationBar: AttendanceSearchBar(
              controller: _searchController,
              bottomViewInset: MediaQuery.viewInsetsOf(context).bottom,
              onChanged: _cubit.onSearch,
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    unawaited(_cubit.close());
    unawaited(_kodasCubit.close());
    super.dispose();
  }
}
