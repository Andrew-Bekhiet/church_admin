import 'dart:async';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/logging/domain/models/log_record.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/meetings_dao.dart';
import 'package:church_admin/src/core/utils/date_time_extensions.dart';
import 'package:church_admin/src/features/attendance/application/arranged_roster.dart';
import 'package:church_admin/src/features/attendance/application/attendance_grouping.dart';
import 'package:church_admin/src/features/attendance/application/attendance_mark_writer.dart';
import 'package:church_admin/src/features/attendance/application/attendance_past.dart';
import 'package:church_admin/src/features/attendance/application/attendance_presence_filter.dart';
import 'package:church_admin/src/features/attendance/application/attendance_save_tracking.dart';
import 'package:church_admin/src/features/attendance/application/attendance_search.dart';
import 'package:church_admin/src/features/attendance/application/attendance_sorting.dart';
import 'package:church_admin/src/features/attendance/application/attendance_undo_presenter.dart';
import 'package:church_admin/src/features/attendance/application/live_attendance.dart';
import 'package:church_admin/src/features/attendance/application/meeting_roster.dart';
import 'package:church_admin/src/features/attendance/application/record_attendance_analytics.dart';
import 'package:church_admin/src/features/attendance/application/record_attendance_state.dart';
import 'package:church_admin/src/features/attendance/application/right_guarded_undo_presenter.dart';
import 'package:church_admin/src/features/attendance/application/scaffold_attendance_undo_presenter.dart';
import 'package:church_admin/src/features/attendance/domain/models/attendance_record.dart';
import 'package:church_admin/src/features/attendance/domain/models/attendance_roster_access.dart';
import 'package:church_admin/src/features/attendance/domain/models/meeting_roster_entry.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_bloc.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_edit_rights.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:clock/clock.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart' show DateUtils, TimeOfDay;

class RecordAttendanceCubit extends Cubit<RecordAttendanceState> {
  static const int defaultStreakWindowDays = 60;

  static const Duration searchDebounce = Duration(milliseconds: 300);

  final MeetingsDAO _dao;
  final AttendanceMarkWriter _markWriter;
  final AttendancePast _past;
  final LoggingService _loggingService;
  final MeetingRoster _meetingRoster;
  final AuthBloc _authBloc;
  final AttendanceUndoPresenter _presenter;
  final RecordAttendanceAnalytics _analytics;

  final AttendanceSearch _search = AttendanceSearch(debounce: searchDebounce);
  StreamSubscription<String>? _searchSub;

  Meeting _meeting;
  DateTime _selectedDate;

  AttendanceRosterAccess _access;
  StreamSubscription<User?>? _userSub;

  AttendancePresenceFilter _presenceFilter = AttendancePresenceFilter.all;
  AttendanceGrouping _grouping = AttendanceGrouping.studyYear;
  AttendanceSorting _sort = AttendanceSorting.byName();

  int _streakWindowDays = defaultStreakWindowDays;

  StreamSubscription<List<AttendanceRecord>>? _attendanceSub;
  final LiveAttendance _liveAttendance = LiveAttendance();

  ArrangedRoster _roster = ArrangedRoster.empty;

  bool get _asServant => _access.audienceView.asServant;

  RecordAttendanceCubit({
    required this._meeting,
    required this._dao,
    required this._authBloc,
    required AnalyticsService analyticsService,
    required this._loggingService,
    DateTime? initialDate,
    AttendanceUndoPresenter? presenter,
  }) : _markWriter = AttendanceMarkWriter(_dao),
       _past = AttendancePast(_dao),
       _meetingRoster = MeetingRoster(_dao),
       _presenter = presenter ?? const ScaffoldAttendanceUndoPresenter(),
       _analytics = RecordAttendanceAnalytics(analyticsService),
       _selectedDate = DateUtils.dateOnly(initialDate ?? clock.now()),
       _access = AttendanceRosterAccess.of(
         user: _authBloc.currentUserData,
         meeting: _meeting,
         day: DateUtils.dateOnly(initialDate ?? clock.now()),
       ),
       super(const RecordAttendanceLoading()) {
    unawaited(_restartSession());
    _userSub = _authBloc.userDataStream.listen(
      (user) => _changeAccess(_access.withUser(user)),
    );
    _searchSub = _search.settledQueries.listen((_) => _emitLoaded());
  }

  int indexForLetter(String letter) => _roster.indexForLetter(letter);

  void trackForCurrentMeeting(
    AttendanceAnalyticsEvent Function(Meeting meeting) eventFor,
  ) => _analytics.track(eventFor(_meeting));

  void switchMeeting(Meeting meeting) {
    if (meeting.id == _meeting.id) return;

    _meeting = meeting;
    _access = AttendanceRosterAccess.of(
      user: _authBloc.currentUserData,
      meeting: _meeting,
      day: _selectedDate,
    );
    _liveAttendance.reset();
    _past.clear();
    unawaited(_restartSession());
  }

  void selectDate(DateTime date) {
    final dayOnly = DateUtils.dateOnly(date);
    if (dayOnly == _selectedDate) return;

    _analytics.maybeTrackDateChange(state, dayOnly);
    _selectedDate = dayOnly;
    _access = _access.withDay(dayOnly);
    _liveAttendance.reset();
    _subscribeAttendance();
    _reloadAttendanceAnalyses();
  }

  void toggleAudience() {
    if (!_access.canToggleAudience) return;

    _changeAccess(_access.withAudienceToggled());
    _analytics.track(
      AttendanceAudienceViewToggle(_meeting, _access.audienceView),
    );
  }

  void changeOldDayEditing({required bool isOn}) =>
      _changeAccess(_access.withOldDayEditing(isOn: isOn));

  void _changeAccess(AttendanceRosterAccess access) {
    if (access == _access) return;

    final isSameAudience = access.audienceView == _access.audienceView;
    _access = access;
    isSameAudience ? _emitLoaded() : _reloadAttendanceAnalyses();
  }

  void togglePresenceFilter(AttendancePresenceFilter tapped) {
    final isReset = tapped == _presenceFilter;
    final filter = isReset ? AttendancePresenceFilter.all : tapped;
    if (_presenceFilter == filter) return;

    _analytics.maybeTrackPresenceFilterChange(state, filter, isReset: isReset);
    _presenceFilter = filter;
    _emitLoaded();
  }

  void changeGrouping(AttendanceGrouping grouping) {
    if (_grouping == grouping) return;

    _grouping = grouping;
    _emitLoaded();
  }

  void changeSorting(AttendanceSorting sort) {
    if (_sort == sort) return;

    _sort = sort;
    _emitLoaded();
  }

  void changeStreakWindow(int days) {
    if (_streakWindowDays == days) return;

    _streakWindowDays = days;
    _reloadAttendanceAnalyses();
  }

  void _reloadAttendanceAnalyses() {
    _past.clearTrackRecords();
    _emitLoaded();
    unawaited(_loadAttendanceAnalyses());
  }

  void onSearch(String? query) => _search.type(query);

  void retry() => unawaited(_restartSession());

  Future<void> toggleAttendance(MeetingRosterEntry entry) async {
    if (!_access.mode.canRecordAttendance) return;

    final access = _access;
    final presenter = _analytics.withUndoTracking(
      RightGuardedUndoPresenter(
        _presenter,
        hasRight: () => access.hasRecordingRight(_authBloc.currentUserData),
      ),
      _meeting,
      entry,
    );
    final key = (entry.person.id, _asServant);
    final newIsPresent = _liveAttendance.effectiveRecord(key) == null;
    final attendanceTime = newIsPresent
        ? _selectedDate.replaceTime(clock.now())
        : null;

    await _runOptimisticAttendance(
      entry: entry,
      optimisticTime: attendanceTime,
      tracking: _analytics.markTracking(state, entry, newIsPresent),
      action: () => _markWriter.save(
        entry,
        meeting: _meeting,
        asServant: _asServant,
        attendanceTime: attendanceTime,
        presenter: presenter,
      ),
    );
  }

  Future<void> updateEntryAttendanceTime(
    MeetingRosterEntry entry,
    TimeOfDay time,
  ) async {
    final record = entry.attendance;
    if (record == null ||
        !_access.mode.canRecordAttendance ||
        !_access.audienceView.matches(entry)) {
      return;
    }

    final newDatetime = _selectedDate.replaceTimeOfDay(time);
    if (newDatetime == record.datetime) return;

    if (newDatetime.isAfter(clock.now())) {
      _presenter.showError(t.attendance.failure.timeInFuture);
      _analytics.trackRejectedTimeEdit(_meeting, record);

      return;
    }

    await _runOptimisticAttendance(
      entry: entry,
      optimisticTime: newDatetime,
      tracking: _analytics.timeEditTracking(_meeting, record),
      action: () => _dao.updateAttendanceTime(
        attendanceRecordId: record.id,
        datetime: newDatetime,
      ),
    );
  }

  Future<void> _runOptimisticAttendance({
    required MeetingRosterEntry entry,
    required DateTime? optimisticTime,
    required AttendanceSaveTracking tracking,
    required Future<void> Function() action,
  }) async {
    final key = (entry.person.id, _asServant);
    if (_liveAttendance.isPending(key)) return;

    _liveAttendance.beginOptimisticMark(
      key,
      meetingId: _meeting.id,
      time: optimisticTime,
    );
    if (optimisticTime != null) _past.addRecordedDay(_selectedDate);
    _emitLoaded();

    try {
      await action();
      tracking.trackOutcome(isSaved: true);
    } catch (error, stackTrace) {
      tracking.trackOutcome(isSaved: false);
      _liveAttendance.rollbackOptimistic(key);
      _logError(error, stackTrace);

      if (!isClosed) {
        _presenter.showError(t.attendance.failure.attendanceNotSaved);
      }
    } finally {
      _liveAttendance.endInFlight(key);
      _emitLoaded();
    }
  }

  Future<void> _restartSession() async {
    try {
      _meetingRoster.markLoading();
      _emitLoaded();
      await _meetingRoster.loadOf(
        _meeting,
        groupByStudyYear: _grouping == AttendanceGrouping.studyYear,
      );
      if (isClosed) return;

      _emitLoaded();
      _subscribeAttendance();
      unawaited(_loadAttendanceAnalyses());
      unawaited(_showOrLogFailure(_past.loadRecordedDaysOf(_meeting)));
    } catch (error, stackTrace) {
      _onRosterError(error, stackTrace);
    }
  }

  Future<void> _loadAttendanceAnalyses() => _showOrLogFailure(
    _past.loadTrackRecordsBefore(
      _selectedDate,
      meeting: _meeting,
      windowDays: _streakWindowDays,
      asServant: _asServant,
    ),
  );

  Future<void> _showOrLogFailure(Future<void> loadedPast) async {
    try {
      await loadedPast;
    } catch (error, stackTrace) {
      _logError(error, stackTrace);
    }

    _emitLoaded();
  }

  void _subscribeAttendance() {
    unawaited(_attendanceSub?.cancel());
    _attendanceSub = _dao
        .streamAttendanceHistory(
          meetingId: _meeting.id,
          fromDate: _selectedDate,
          toDate: DateUtils.addDaysToDate(_selectedDate, 1),
        )
        .listen(_onServerAttendanceRecords, onError: _onRosterError);
  }

  void _onServerAttendanceRecords(List<AttendanceRecord> records) {
    if (isClosed) return;

    if (records.isNotEmpty) _past.addRecordedDay(_selectedDate);
    _liveAttendance.refreshWithServerRecords(records);
    _emitLoaded();
  }

  void _onRosterError(Object error, StackTrace stackTrace) {
    _logError(error, stackTrace);
    if (isClosed) return;

    _meetingRoster.markFailed();
    _emitLoaded();
  }

  void _emitLoaded() {
    if (isClosed) return;

    final allEligibleEntries = _liveAttendance
        .applyTo(_meetingRoster.entries, personsAnalyses: _past.trackRecords)
        .where(_access.audienceView.matches)
        .toList();

    _roster = ArrangedRoster.of(
      allEligibleEntries,
      presenceFilter: _presenceFilter,
      sort: _sort,
      searchQuery: _search.settledQuery,
    );

    final isPresenceFilterWaitingForRecords =
        _meetingRoster.status == RosterStatus.ready &&
        _presenceFilter != AttendancePresenceFilter.all &&
        !_liveAttendance.haveServerRecordsArrived;

    final loaded = RecordAttendanceLoaded(
      meeting: _meeting,
      selectedDate: _selectedDate,
      access: _access,
      canChangeKodasVisibility: MeetingEditRights.of(
        _authBloc.currentUserData,
      ).mayEdit(_meeting),
      presenceFilter: _presenceFilter,
      grouping: _grouping,
      sort: _sort,
      rosterStatus: isPresenceFilterWaitingForRecords
          ? RosterStatus.loading
          : _meetingRoster.status,
      searchQuery: _search.settledQuery,
      recordedDays: _past.recordedDays,
      entries: _roster.entries,
      gutterLetters: _roster.gutterLetters,
      streakWindowDays: _streakWindowDays,
      presentCount: _liveAttendance.haveServerRecordsArrived
          ? allEligibleEntries.where((e) => e.attended).length
          : null,
      eligibleCount: allEligibleEntries.length,
    );
    _analytics.maybeTrackRosterChange(state, loaded);
    emit(loaded);
  }

  void _logError(Object error, StackTrace stackTrace) => unawaited(
    _loggingService.exception(
      LogRecord(
        moduleName: '$RecordAttendanceCubit',
        error: error,
        stackTrace: stackTrace,
      ),
    ),
  );

  @override
  Future<void> close() async {
    await _userSub?.cancel();
    await _attendanceSub?.cancel();
    await _searchSub?.cancel();
    await _search.close();
    await super.close();
  }
}
