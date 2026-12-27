import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:church_admin/src/features/attendance/application/attendance_undo_presenter.dart';
import 'package:church_admin/src/features/attendance/application/live_records.dart';
import 'package:church_admin/src/features/attendance/application/right_guarded_undo_presenter.dart';
import 'package:church_admin/src/features/attendance/application/scaffold_attendance_undo_presenter.dart';
import 'package:clock/clock.dart';
import 'package:collection/collection.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart'
    show DateTimeRange, DateUtils, TimeOfDay;
import 'package:rxdart/rxdart.dart';

class RecordAttendanceCubit extends Cubit<RecordAttendanceState> {
  static const int defaultStreakWindowDays = 60;

  static const Duration searchDebounce = Duration(milliseconds: 300);
  static const AttendanceNameAlphabet _alphabet = AttendanceNameAlphabet();

  final MeetingsDAO _dao;
  final AuthBloc _authBloc;
  final AttendanceUndoPresenter _presenter;
  final RecordAttendanceAnalytics _analytics;

  final BehaviorSubject<String?> _searchSubject = BehaviorSubject.seeded(null);
  StreamSubscription<String?>? _searchSub;
  String _searchQuery = '';

  Meeting _meeting;
  DateTime _selectedDate;

  late AttendanceRosterAccess _access;
  StreamSubscription<User?>? _userSub;

  AttendancePresenceFilter _presenceFilter = AttendancePresenceFilter.all;
  AttendanceGrouping _grouping = AttendanceGrouping.studyYear;
  AttendanceSorting _sort = AttendanceSorting.byName();

  int _rosterRequestId = 0;
  List<MeetingRosterEntry> _rosterPersons = const [];

  int _trackRequestId = 0;
  Map<String, PersonMeetingAttendanceAnalysis> _personsAttendanceAnalyses =
      const {};
  int _streakWindowDays = defaultStreakWindowDays;

  StreamSubscription<List<AttendanceRecord>>? _attendanceSub;
  final LiveRecords<(String personId, bool asServant), AttendanceRecord>
  _liveAttendance = LiveRecords(keyOf: (r) => (r.personId, r.asServant));
  Set<DateTime> _recordedDays = const {};

  RosterStatus _rosterStatus = RosterStatus.loading;
  Map<String, int> _gutterIndex = const {};

  bool get _asServant => _access.audienceView.asServant;

  AttendanceSorting get _effectiveSort => switch (_grouping) {
    AttendanceGrouping.none => _sort,
    AttendanceGrouping.studyYear => AttendanceSortingByStudyYear(then: _sort),
  };

  RecordAttendanceCubit({
    required this._meeting,
    DateTime? initialDate,
    MeetingsDAO? dao,
    AuthBloc? authBloc,
    AttendanceUndoPresenter? presenter,
    AnalyticsService? analyticsService,
  }) : _dao = dao ?? DatabaseService.I.meetings,
       _authBloc = authBloc ?? AuthBloc.I,
       _presenter = presenter ?? const ScaffoldAttendanceUndoPresenter(),
       _analytics = RecordAttendanceAnalytics(analyticsService),
       _selectedDate = DateUtils.dateOnly(initialDate ?? clock.now()),
       super(const RecordAttendanceLoading()) {
    _forceSwitchMeeting(_meeting);
    _userSub = _authBloc.userDataStream.listen(
      (user) => _changeAccess(_access.withUser(user)),
    );

    _searchSub = _searchSubject
        .debounceTime(searchDebounce)
        .map((query) => query?.trim().toLowerCase() ?? '')
        .distinct((a, b) => a == b)
        .doOnData((query) => _searchQuery = query)
        .listen((_) => _emitLoaded());
  }

  int indexForLetter(String letter) => _gutterIndex[letter] ?? -1;

  void trackForCurrentMeeting(
    AttendanceAnalyticsEvent Function(Meeting meeting) eventFor,
  ) => _analytics.track(eventFor(_meeting));

  void switchMeeting(Meeting meeting) {
    if (meeting.id == _meeting.id) return;

    _forceSwitchMeeting(meeting);
  }

  void _forceSwitchMeeting(Meeting meeting) {
    _meeting = meeting;
    _access = AttendanceRosterAccess.of(
      user: _authBloc.currentUserData,
      meeting: _meeting,
      day: _selectedDate,
    );
    _liveAttendance.reset();
    _personsAttendanceAnalyses = const {};
    _recordedDays = const {};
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

  void changeOldDayEditing({required bool isOn}) {
    final access = _access.withOldDayEditing(isOn: isOn);
    if (access == _access) return;

    _analytics.track(
      AttendanceOldDayEditingToggle(_meeting, isOn: isOn, day: _selectedDate),
    );
    _changeAccess(access);
  }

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
    _personsAttendanceAnalyses = const {};
    _emitLoaded();
    unawaited(_loadAttendanceAnalyses());
  }

  void onSearch(String? query) => _searchSubject.sink.add(query);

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
    final personId = entry.person.id;
    final effectiveAttendanceRecord = _liveAttendance.effectiveRecord((
      personId,
      _asServant,
    ));
    final newIsPresent = effectiveAttendanceRecord == null;
    final attendanceTime = _selectedDate.replaceTime(clock.now());

    await _runOptimisticAttendance(
      entry: entry,
      optimisticTime: newIsPresent ? attendanceTime : null,
      tracking: _analytics.markTracking(state, entry, newIsPresent),
      action: () async {
        if (newIsPresent) {
          final record = await _dao.markAttendance(
            meetingId: _meeting.id,
            personId: personId,
            asServant: _asServant,
            datetime: attendanceTime,
          );

          presenter.showUndo(
            personName: entry.person.name,
            change: AttendanceUndoableChange.markedPresent,
            onUndo: () => _dao.unmarkAttendance(attendanceRecordId: record.id),
          );
        } else if (entry.attendance?.id case final attendanceRecordId?) {
          final record = await _dao.unmarkAttendance(
            attendanceRecordId: attendanceRecordId,
          );

          presenter.showUndo(
            personName: entry.person.name,
            change: AttendanceUndoableChange.markedAbsent,
            onUndo: () => _dao.markAttendance(
              meetingId: record.meetingId,
              personId: record.personId,
              datetime: record.datetime,
              asServant: record.asServant,
            ),
          );
        }
      },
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
      _presenter.showError('لا يمكن تسجيل الحضور في وقت لم يأت بعد');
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
    final personId = entry.person.id;
    final key = (personId, _asServant);
    if (_liveAttendance.isPending(key)) return;

    _liveAttendance.beginOptimistic(key, switch (optimisticTime) {
      null => null,
      final time => AttendanceRecord(
        id: _meeting.id,
        meetingId: _meeting.id,
        personId: personId,
        datetime: time,
        asServant: _asServant,
      ),
    });
    if (optimisticTime != null) {
      _recordedDays = {..._recordedDays, _selectedDate};
    }
    _emitLoaded();

    try {
      await action();
      tracking.trackOutcome(isSaved: true);
    } catch (error, stackTrace) {
      tracking.trackOutcome(isSaved: false);
      _liveAttendance.rollbackOptimistic(key);
      _logError(error, stackTrace);

      if (!isClosed) _presenter.showError('تعذر حفظ الحضور، حاول مرة أخرى');
    } finally {
      _liveAttendance.endInFlight(key);
      _emitLoaded();
    }
  }

  Future<void> _restartSession() async {
    try {
      await _loadRoster(showLoading: true);
      if (isClosed) return;
      _subscribeAttendance();
      unawaited(_loadAttendanceAnalyses());
      unawaited(_loadRecordedDays());
    } catch (error, stackTrace) {
      _onRosterError(error, stackTrace);
    }
  }

  Future<void> _loadRecordedDays() async {
    try {
      final analysis = await _dao.getMeetingsAttendanceAnalysis(
        subject: MeetingAnalysisSubject(_meeting),
        range: DateTimeRange(start: DateTime(2019), end: DateTime.now()),
      );
      if (isClosed) return;

      _recordedDays = {...analysis.attendedDays, ..._recordedDays};
      _emitLoaded();
    } catch (error, stackTrace) {
      _logError(error, stackTrace);
    }
  }

  Future<void> _loadAttendanceAnalyses() async {
    final requestId = ++_trackRequestId;

    try {
      final attendanceAnalyses = await _dao.getAttendanceAnalyses(
        meeting: _meeting,
        // Ends the day before selectedDate so marking attendance today doesn't
        // retroactively change the shown incoming track record.
        range: DateTimeRange(
          start: DateUtils.addDaysToDate(_selectedDate, -_streakWindowDays),
          end: DateUtils.addDaysToDate(_selectedDate, -1),
        ),
        asServant: _asServant,
      );

      if (requestId != _trackRequestId || isClosed) return;

      _personsAttendanceAnalyses = {
        for (final analysis in attendanceAnalyses) analysis.personId: analysis,
      };
      _emitLoaded();
    } catch (error, stackTrace) {
      _logError(error, stackTrace);

      if (requestId != _trackRequestId || isClosed) return;

      _personsAttendanceAnalyses = const {};
      _emitLoaded();
    }
  }

  Future<void> _loadRoster({required bool showLoading}) async {
    if (showLoading) {
      _rosterStatus = RosterStatus.loading;
      _rosterPersons = const [];
      _emitLoaded();
    }

    final requestId = ++_rosterRequestId;

    final entries = await _dao.getMeetingRoster(
      meetingId: _meeting.id,
      groupByStudyYear: _grouping == AttendanceGrouping.studyYear,
    );

    if (requestId != _rosterRequestId || isClosed) return;

    _rosterPersons = entries;
    _rosterStatus = RosterStatus.ready;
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

    if (records.isNotEmpty) _recordedDays = {..._recordedDays, _selectedDate};
    _liveAttendance.refreshWithServerRecords(records);
    _emitLoaded();
  }

  void _onRosterError(Object error, StackTrace stackTrace) {
    _logError(error, stackTrace);
    if (isClosed) return;

    _rosterStatus = RosterStatus.error;
    _emitLoaded();
  }

  void _emitLoaded() {
    if (isClosed) return;

    final allEligibleEntries = _rosterPersons
        .map(_withLiveAttendanceAndAnalysis)
        .where(_access.audienceView.matches)
        .toList();

    final filteredEntries = allEligibleEntries
        .where(_presenceFilter.matches)
        .where((e) => e.matchesSearch(_searchQuery))
        .toList();

    final sorted = filteredEntries.sorted(_effectiveSort.compare);

    _gutterIndex = _alphabet.buildGutterLettersIndex(
      sorted,
      nameOf: (e) => e.person.name,
      navigable: (e) =>
          !(_presenceFilter == AttendancePresenceFilter.all &&
              _sort is AttendanceSortingByTime) ||
          !e.attended,
    );
    final sortedGutterLetters = _alphabet.sortGutterLettersFirst(
      _gutterIndex.keys.toList(),
    );

    final isPresenceFilterWaitingForRecords =
        _rosterStatus == RosterStatus.ready &&
        _presenceFilter != AttendancePresenceFilter.all &&
        !_liveAttendance.haveServerRecordsArrived;

    final loaded = RecordAttendanceLoaded(
      meeting: _meeting,
      selectedDate: _selectedDate,
      access: _access,
      presenceFilter: _presenceFilter,
      grouping: _grouping,
      sort: _sort,
      rosterStatus: isPresenceFilterWaitingForRecords
          ? RosterStatus.loading
          : _rosterStatus,
      searchQuery: _searchQuery,
      recordedDays: _recordedDays,
      entries: sorted,
      gutterLetters: sortedGutterLetters,
      streakWindowDays: _streakWindowDays,
      presentCount: _liveAttendance.haveServerRecordsArrived
          ? allEligibleEntries.where((e) => e.attended).length
          : null,
      eligibleCount: allEligibleEntries.length,
    );
    _analytics.maybeTrackRosterChange(state, loaded);
    emit(loaded);
  }

  MeetingRosterEntry _withLiveAttendanceAndAnalysis(MeetingRosterEntry entry) {
    final record = _liveAttendance.effectiveRecord((
      entry.person.id,
      entry.asServant,
    ));

    return entry.copyWith(
      attendanceRecord: record,
      personAttendanceAnalysis: _personsAttendanceAnalyses[entry.person.id],
    );
  }

  void _logError(Object error, StackTrace stackTrace) => unawaited(
    LoggingService.I.exception(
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
    await _searchSubject.close();
    await super.close();
  }
}
