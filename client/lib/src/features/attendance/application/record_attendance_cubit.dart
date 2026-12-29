import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:church_admin/src/features/attendance/application/arranged_roster.dart';
import 'package:church_admin/src/features/attendance/application/attendance_mark_writer.dart';
import 'package:church_admin/src/features/attendance/application/attendance_past.dart';
import 'package:church_admin/src/features/attendance/application/attendance_undo_presenter.dart';
import 'package:church_admin/src/features/attendance/application/live_records.dart';
import 'package:church_admin/src/features/attendance/application/scaffold_attendance_undo_presenter.dart';
import 'package:clock/clock.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart' show DateUtils, TimeOfDay;
import 'package:rxdart/rxdart.dart';

class RecordAttendanceCubit extends Cubit<RecordAttendanceState> {
  static const int defaultStreakWindowDays = 60;

  static const Duration searchDebounce = Duration(milliseconds: 300);

  final MeetingsDAO _dao;
  final AttendanceMarkWriter _markWriter;
  final AttendancePast _past;
  final AuthBloc _authBloc;
  final AttendanceUndoPresenter _presenter;
  final RecordAttendanceAnalytics _analytics;

  final BehaviorSubject<String?> _searchSubject = BehaviorSubject.seeded(null);
  StreamSubscription<String?>? _searchSub;
  String _searchQuery = '';

  Meeting _meeting;
  DateTime _selectedDate;

  AttendanceRosterAudienceView _audienceView =
      AttendanceRosterAudienceView.persons;
  AttendanceRecordRights _recordAttendanceRights = AttendanceRecordRights.none;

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
  ArrangedRoster _roster = ArrangedRoster.empty;

  bool get _asServant => _audienceView.asServant;

  RecordAttendanceCubit({
    required this._meeting,
    DateTime? initialDate,
    MeetingsDAO? dao,
    AuthBloc? authBloc,
    AttendanceUndoPresenter? presenter,
    AnalyticsService? analyticsService,
  }) : _dao = dao ?? DatabaseService.I.meetings,
       _markWriter = AttendanceMarkWriter(dao ?? DatabaseService.I.meetings),
       _past = AttendancePast(dao ?? DatabaseService.I.meetings),
       _authBloc = authBloc ?? AuthBloc.I,
       _presenter = presenter ?? const ScaffoldAttendanceUndoPresenter(),
       _analytics = RecordAttendanceAnalytics(analyticsService),
       _selectedDate = DateUtils.dateOnly(initialDate ?? DateTime.now()),
       super(const RecordAttendanceLoading()) {
    _forceSwitchMeeting(_meeting);

    _searchSub = _searchSubject
        .debounceTime(searchDebounce)
        .map((query) => query?.trim().toLowerCase() ?? '')
        .distinct((a, b) => a == b)
        .doOnData((query) => _searchQuery = query)
        .listen((_) => _emitLoaded());
  }

  int indexForLetter(String letter) => _roster.indexForLetter(letter);

  void trackForCurrentMeeting(
    AttendanceAnalyticsEvent Function(Meeting meeting) eventFor,
  ) => _analytics.track(eventFor(_meeting));

  void switchMeeting(Meeting meeting) {
    if (meeting.id == _meeting.id) return;

    _forceSwitchMeeting(meeting);
  }

  void _forceSwitchMeeting(Meeting meeting) {
    _meeting = meeting;
    _recordAttendanceRights = AttendanceRecordRights.resolve(
      user: _authBloc.currentUserData,
      meeting: _meeting,
    );
    _audienceView = _recordAttendanceRights.initialViewFor(_meeting);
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
    _liveAttendance.reset();
    _personsAttendanceAnalyses = const {};
    _subscribeAttendance();
    unawaited(_loadAttendanceAnalyses());
  }

  void toggleAudience() {
    if (!_recordAttendanceRights.canToggleAudienceOf(_meeting)) return;

    _audienceView = _audienceView.toggled;
    _personsAttendanceAnalyses = const {};
    _emitLoaded();
    unawaited(_loadAttendanceAnalyses());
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
    _personsAttendanceAnalyses = const {};
    _emitLoaded();
    unawaited(_loadAttendanceAnalyses());
  }

  void onSearch(String? query) => _searchSubject.sink.add(query);

  void retry() => unawaited(_restartSession());

  Future<void> toggleAttendance(MeetingRosterEntry entry) {
    final presenter = _analytics.withUndoTracking(_presenter, _meeting, entry);
    final key = (entry.person.id, _asServant);
    final newIsPresent = _liveAttendance.effectiveRecord(key) == null;
    final attendanceTime = _selectedDate.replaceTime(DateTime.now());

    return _runOptimisticAttendance(
      entry: entry,
      optimisticTime: newIsPresent ? attendanceTime : null,
      tracking: _analytics.markTracking(state, entry, newIsPresent),
      action: () => newIsPresent
          ? _markWriter.markPresent(
              entry,
              meeting: _meeting,
              asServant: _asServant,
              datetime: attendanceTime,
              presenter: presenter,
            )
          : _markWriter.markAbsent(entry, presenter: presenter),
    );
  }

  Future<void> updateEntryAttendanceTime(
    MeetingRosterEntry entry,
    TimeOfDay time,
  ) async {
    final record = entry.attendance;
    if (record == null) return;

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
    final key = (entry.person.id, _asServant);
    if (_liveAttendance.isPending(key)) return;

    _liveAttendance.beginOptimistic(key, switch (optimisticTime) {
      null => null,
      final time => AttendanceRecord(
        id: _meeting.id,
        meetingId: _meeting.id,
        personId: entry.person.id,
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
      final days = await _past.recordedDaysOf(_meeting);
      if (isClosed || _recordedDays.containsAll(days)) return;

      _recordedDays = {...days, ..._recordedDays};
      _emitLoaded();
    } catch (error, stackTrace) {
      _logError(error, stackTrace);
    }
  }

  Future<void> _loadAttendanceAnalyses() async {
    final requestId = ++_trackRequestId;

    try {
      final trackRecords = await _past.trackRecordsBefore(
        _selectedDate,
        meeting: _meeting,
        windowDays: _streakWindowDays,
        asServant: _asServant,
      );

      if (requestId != _trackRequestId || isClosed) return;

      _personsAttendanceAnalyses = trackRecords;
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
        .map(
          (entry) => entry.copyWith(
            attendanceRecord: _liveAttendance.effectiveRecord((
              entry.person.id,
              entry.asServant,
            )),
            personAttendanceAnalysis:
                _personsAttendanceAnalyses[entry.person.id],
          ),
        )
        .where(_audienceView.matches)
        .toList();

    _roster = ArrangedRoster.of(
      allEligibleEntries,
      presenceFilter: _presenceFilter,
      grouping: _grouping,
      sort: _sort,
      searchQuery: _searchQuery,
    );

    final loaded = RecordAttendanceLoaded(
      meeting: _meeting,
      selectedDate: _selectedDate,
      audienceView: _audienceView,
      canToggleAudience: _recordAttendanceRights.canToggleAudienceOf(_meeting),
      canChangeKodasVisibility: MeetingEditRights.of(
        _authBloc.currentUserData,
      ).mayEdit(_meeting),
      presenceFilter: _presenceFilter,
      grouping: _grouping,
      sort: _sort,
      rosterStatus: _rosterStatus,
      searchQuery: _searchQuery,
      recordedDays: _recordedDays,
      entries: _roster.entries,
      gutterLetters: _roster.gutterLetters,
      streakWindowDays: _streakWindowDays,
      presentCount: allEligibleEntries.where((e) => e.attended).length,
      eligibleCount: allEligibleEntries.length,
    );
    _analytics.maybeTrackRosterChange(state, loaded);
    emit(loaded);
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
    await _attendanceSub?.cancel();
    await _searchSub?.cancel();
    await _searchSubject.close();
    await super.close();
  }
}
