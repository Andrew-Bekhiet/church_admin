import 'dart:async';

import 'package:church_admin/src/features/attendance/application/record_attendance_cubit.dart';
import 'package:church_admin/src/features/attendance/application/record_attendance_state.dart';
import 'package:church_admin/src/features/attendance/application/record_kodas_cubit.dart';
import 'package:church_admin/src/features/attendance/domain/models/meeting.dart';
import 'package:church_admin/src/features/attendance/presentation/screens/body/record_attendance_loaded_view.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/attendance_search_bar.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/select_search_text_on_attendance_marked.dart';
import 'package:church_admin/src/features/fingerprint_attendance/application/fingerprint_last_sync_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class RecordAttendanceScreen extends StatefulWidget {
  final Meeting meeting;

  const RecordAttendanceScreen({required this.meeting, super.key});

  @override
  State<RecordAttendanceScreen> createState() => _RecordAttendanceScreenState();
}

class _RecordAttendanceScreenState extends State<RecordAttendanceScreen> {
  late final RecordAttendanceCubit _cubit = RecordAttendanceCubit(
    meeting: widget.meeting,
  );
  final RecordKodasCubit _kodasCubit = RecordKodasCubit();
  final TextEditingController _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _cubit),
        BlocProvider.value(value: _kodasCubit),
        BlocProvider(create: (_) => FingerprintLastSyncCubit()),
      ],
      child: SelectSearchTextOnAttendanceMarked(
        controller: _searchController,
        child: BlocListener<RecordAttendanceCubit, RecordAttendanceState>(
          listener: (_, state) {
            if (state is! RecordAttendanceLoaded) return;

            _kodasCubit.follow(meeting: state.meeting, day: state.selectedDate);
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
