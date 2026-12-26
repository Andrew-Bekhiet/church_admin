import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:church_admin/src/features/data_export/application/export_operations_storage.dart';
import 'package:clock/clock.dart';
import 'package:collection/collection.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart' show DateTimeRange, DateUtils;
import 'package:open_file/open_file.dart';

class AttendanceExportCubit extends Cubit<AttendanceExportState> {
  static final DateTime _beforeAnyAttendance = DateTime(2019);

  final Meeting meeting;

  final MeetingsDAO _meetingsDao;
  final FunctionsService _functionsService;
  final ExportOperationsStorage _exportOperationsStorage;
  final ShareService _shareService;
  final AnalyticsService _analyticsService;
  final AttendanceExportRights _rights;

  AttendanceExportOptions _options;
  late AttendanceExportForecast _forecast = _forecastFromCounts();

  /// Stays null for an archived meeting, which has no roster to count.
  List<MeetingRosterEntry>? _roster;
  Set<DateTime>? _heldDays;
  bool _hasLoadFailed = false;

  Iterable<Person> get _exportablePersons =>
      (_roster ?? const <MeetingRosterEntry>[])
          .where((entry) => !entry.asServant)
          .map((entry) => entry.person)
          .where(_rights.includesPerson);

  AttendanceExportCubit({
    required this.meeting,
    required AttendanceExportOptions initialOptions,
    MeetingsDAO? meetingsDao,
    FunctionsService? functionsService,
    ExportOperationsStorage? exportOperationsStorage,
    ShareService? shareService,
    AuthBloc? authBloc,
    AnalyticsService? analyticsService,
  }) : _options = initialOptions,
       _meetingsDao = meetingsDao ?? DatabaseService.I.meetings,
       _functionsService = functionsService ?? FunctionsService.I,
       _exportOperationsStorage =
           exportOperationsStorage ?? ExportOperationsStorage.I,
       _shareService = shareService ?? ShareService.I,
       _analyticsService = analyticsService ?? AnalyticsService.I,
       _rights = AttendanceExportRights.resolve(
         user: (authBloc ?? AuthBloc.I).currentUserData,
         meeting: meeting,
       ),
       super(
         AttendanceExportChoosing(
           options: initialOptions,
           forecast: const AttendanceExportCounting(),
         ),
       ) {
    if (!_forecast.canExport) _emitChoosing();
    unawaited(_loadHeldDaysAndRoster());
  }

  void changePeriod(DateTimeRangePreset period) {
    _changeOptions(_options.copyWith(period: period));
    if (_hasLoadFailed) unawaited(_loadHeldDaysAndRoster());
  }

  void changeAudience(MeetingAudience audience) =>
      _changeOptions(_options.copyWith(audience: audience));

  void changeGender(Gender gender) =>
      _changeOptions(_options.copyWith(gender: gender));

  void chooseAllStudyYears() =>
      _changeOptions(_options.copyWith(studyYears: const {}));

  void toggleStudyYear(StudyYear studyYear) {
    final chosen = _options.studyYears;

    _changeOptions(
      _options.copyWith(
        studyYears: chosen.contains(studyYear.order)
            ? chosen.difference({studyYear.order})
            : {...chosen, studyYear.order},
      ),
    );
  }

  Future<void> startExport() async {
    if (state is AttendanceExportInProgress || !_forecast.canExport) return;

    final options = _options;
    final startedAt = clock.now();
    _analyticsService.track(AttendanceExportStart(meeting, options));
    emit(AttendanceExportInProgress(options: options));

    try {
      final file = await _exportOperationsStorage.saveFile(
        downloadUrl: await _functionsService.exportAttendance(
          meeting: meeting,
          options: options,
        ),
        onProgress: (progress) {
          if (isClosed) return;

          emit(
            AttendanceExportInProgress(
              options: options,
              downloadProgress: progress,
            ),
          );
        },
      );
      _trackFinish(startedAt);
      if (isClosed) return;

      emit(AttendanceExportCompleted(options: options, file: file));
    } catch (error, stackTrace) {
      final failure = AttendanceExportFailure.of(error);
      _trackFinish(startedAt, failure: failure);
      if (failure == AttendanceExportFailure.unknown) _log(error, stackTrace);
      if (isClosed) return;

      _showFailure(failure);
    }
  }

  void editOptions() {
    if (state is AttendanceExportInProgress) return;

    _emitChoosing();
  }

  void openFile(DataExportFile file) {
    _analyticsService.track(const AttendanceExportFileOpen());
    unawaited(OpenFile.open(file.path));
  }

  Future<void> shareFile(DataExportFile file) async {
    _analyticsService.track(const AttendanceExportFileShare());

    try {
      await _shareService.shareFile(file.path);
    } catch (error, stackTrace) {
      _log(error, stackTrace);
    }
  }

  void _changeOptions(AttendanceExportOptions options) {
    if (state is AttendanceExportInProgress) return;

    _options = options;
    _forecast = _forecastFromCounts();
    _emitChoosing();
  }

  Future<void> _loadHeldDaysAndRoster() async {
    _hasLoadFailed = false;

    try {
      final (analysis, roster) = await (
        _meetingsDao.getMeetingsAttendanceAnalysis(
          subject: MeetingAnalysisSubject(meeting),
          range: DateTimeRange(start: _beforeAnyAttendance, end: clock.now()),
        ),
        _rosterUnlessArchived(),
      ).wait;

      _heldDays = analysis.aggregateDays
          .map((heldDay) => DateUtils.dateOnly(heldDay.day))
          .toSet();
      _roster = roster;
    } catch (error, stackTrace) {
      _hasLoadFailed = true;
      _log(error, stackTrace);
    }

    _forecast = _forecastFromCounts();
    if (!isClosed && state is AttendanceExportChoosing) _emitChoosing();
  }

  Future<List<MeetingRosterEntry>?> _rosterUnlessArchived() async {
    if (meeting.isArchived) return null;

    return _meetingsDao.getMeetingRoster(
      meetingId: meeting.id,
      groupByStudyYear: false,
    );
  }

  AttendanceExportForecast _forecastFromCounts() {
    if (_options.isPeriodTooLong) return const AttendanceExportPeriodTooLong();
    if (_hasLoadFailed) return const AttendanceExportCountFailed();

    final heldDays = _heldDays;
    if (heldDays == null) return const AttendanceExportCounting();

    final heldDaysCount = heldDays.where(_options.includesDay).length;
    if (heldDaysCount == 0) return const AttendanceExportWithoutDays();

    final roster = _roster;
    if (roster == null) {
      return AttendanceExportCounted(heldDaysCount: heldDaysCount);
    }

    final MeetingAudience(:includesPersons, :includesServants) =
        _options.audience;
    final personsCount = includesPersons
        ? _exportablePersons.where(_options.includesPerson).length
        : null;
    if (personsCount == 0 && !includesServants) {
      return const AttendanceExportWithoutPeople();
    }

    return AttendanceExportCounted(
      heldDaysCount: heldDaysCount,
      personsCount: personsCount,
      // The roster does not tell which study years a servant administers.
      servantsCount: includesServants && !_options.isFiltered
          ? roster.where((entry) => entry.asServant).length
          : null,
    );
  }

  void _showFailure(AttendanceExportFailure failure) {
    switch (failure) {
      case AttendanceExportFailure.noAttendanceDays:
        _forecast = const AttendanceExportWithoutDays();
        _emitChoosing();

      case AttendanceExportFailure.noMatchingPeople:
        _forecast = const AttendanceExportWithoutPeople();
        _emitChoosing();

      case AttendanceExportFailure.offline ||
          AttendanceExportFailure.permissionDenied ||
          AttendanceExportFailure.unknown:
        emit(AttendanceExportFailed(options: _options, failure: failure));
    }
  }

  void _emitChoosing() => emit(
    AttendanceExportChoosing(
      options: _options,
      studyYears: _exportablePersons
          .map((person) => person.studyYear)
          .nonNulls
          .toSet()
          .sortedBy((studyYear) => studyYear.order),
      heldDays: _heldDays ?? const {},
      forecast: _forecast,
    ),
  );

  void _trackFinish(DateTime startedAt, {AttendanceExportFailure? failure}) =>
      _analyticsService.track(
        AttendanceExportFinish(
          duration: clock.now().difference(startedAt),
          failure: failure,
        ),
      );

  void _log(Object error, StackTrace stackTrace) => unawaited(
    LoggingService.I.exception(
      LogRecord(error: error, stackTrace: stackTrace),
    ),
  );
}
