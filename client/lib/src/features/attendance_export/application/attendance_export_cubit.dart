import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:church_admin/src/features/data_export/application/export_operations_storage.dart';
import 'package:clock/clock.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:open_file/open_file.dart';

class AttendanceExportCubit extends Cubit<AttendanceExportState> {
  static const int _wholeRosterLimit = 100000;

  final Meeting meeting;

  final MeetingsDAO _meetingsDao;
  final FunctionsService _functionsService;
  final ExportOperationsStorage _exportOperationsStorage;
  final ShareService _shareService;
  final ConnectivityService _connectivityService;
  final User? Function() _readCurrentUser;
  final AnalyticsService _analyticsService;
  final AttendanceExportRights _rights;

  AttendanceExportOptions _options;
  bool _hasLoadFailed = false;

  /// Null until it loads.
  ExportableAttendance? _exportable;

  AttendanceExportForecast get _forecast {
    if (_options.isPeriodTooLong) return const AttendanceExportPeriodTooLong();
    if (_exportable case final exportable?) {
      return exportable.forecastFor(_options);
    }

    return _hasLoadFailed
        ? const AttendanceExportCountFailed()
        : const AttendanceExportCounting();
  }

  AttendanceExportCubit({
    required this.meeting,
    required AttendanceExportOptions initialOptions,
    required this._readCurrentUser,
    MeetingsDAO? meetingsDao,
    FunctionsService? functionsService,
    ExportOperationsStorage? exportOperationsStorage,
    ShareService? shareService,
    ConnectivityService? connectivityService,
    AnalyticsService? analyticsService,
  }) : _options = initialOptions,
       _meetingsDao = meetingsDao ?? DatabaseService.I.meetings,
       _functionsService = functionsService ?? FunctionsService.I,
       _exportOperationsStorage =
           exportOperationsStorage ?? ExportOperationsStorage.I,
       _shareService = shareService ?? ShareService.I,
       _connectivityService = connectivityService ?? ConnectivityService.I,
       _analyticsService = analyticsService ?? AnalyticsService.I,
       _rights = AttendanceExportRights.resolve(
         user: _readCurrentUser(),
         meeting: meeting,
       ),
       super(
         AttendanceExportChoosing(
           options: initialOptions,
           forecast: const AttendanceExportCounting(),
         ),
       ) {
    if (!_forecast.canExport) _emitChoosing();
    unawaited(_loadExportable());
  }

  void changePeriod(DateTimeRangePreset period) {
    if (_hasLoadFailed) unawaited(_loadExportable());
    _changeOptions(_options.copyWith(period: period));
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
    final canExport = switch (state) {
      AttendanceExportChoosing(:final forecast) => forecast.canExport,
      AttendanceExportInProgress() => false,
      AttendanceExportCompleted() || AttendanceExportFailed() => true,
    };
    if (!canExport) return;

    final options = _options;
    final startedAt = clock.now();
    final exporterUid = _readCurrentUser()?.uid;
    final deletionsCountBeforeRequest = _exportOperationsStorage.deletionsCount;
    _analyticsService.track(AttendanceExportStart(meeting, options));
    emit(AttendanceExportInProgress(options: options));

    try {
      final downloadUrl = await _functionsService.exportAttendance(
        options.createRequestFor(meeting),
      );
      final isExporterSignedIn = _readCurrentUser()?.uid == exporterUid;
      if (!isExporterSignedIn) return;

      final file = await _exportOperationsStorage.saveFile(
        downloadUrl: downloadUrl,
        deletionsCountBeforeRequest: deletionsCountBeforeRequest,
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
      _trackFinish(clock.now().difference(startedAt));
      if (isClosed) return;

      emit(AttendanceExportCompleted(options: options, file: file));
    } catch (error, stackTrace) {
      final duration = clock.now().difference(startedAt);
      final failure = await _failureBehind(error);
      _trackFinish(duration, failure: failure);
      if (failure
          case AttendanceExportFailure.timedOut ||
              AttendanceExportFailure.unknown) {
        _log(error, stackTrace);
      }
      if (isClosed) return;

      _showFailure(failure);
    }
  }

  void editOptions() {
    if (state is AttendanceExportInProgress) return;

    _emitChoosing();
  }

  /// Whether an app opened the file.
  Future<bool> tryOpenFile(DataExportFile file) async {
    _analyticsService.track(const AttendanceExportFileOpen());

    try {
      final result = await OpenFile.open(file.path);
      if (result.type == ResultType.done) return true;

      final hasNoApp = result.type == ResultType.noAppToOpen;
      _analyticsService.track(
        AttendanceExportFileOpenFail(
          hasNoApp
              ? AttendanceExportFileOpenFailure.noApp
              : AttendanceExportFileOpenFailure.other,
        ),
      );

      return false;
    } catch (error, stackTrace) {
      _analyticsService.track(
        const AttendanceExportFileOpenFail(
          AttendanceExportFileOpenFailure.other,
        ),
      );
      _log(error, stackTrace);

      return false;
    }
  }

  Future<void> shareFile(DataExportFile file) async {
    _analyticsService.track(const AttendanceExportFileShare());

    try {
      await _shareService.shareFile(file.path);
    } catch (error, stackTrace) {
      _log(error, stackTrace);
    }
  }

  Future<AttendanceExportFailure> _failureBehind(Object error) async {
    final failure = AttendanceExportFailure.of(error);
    if (failure != AttendanceExportFailure.unknown) return failure;

    try {
      return await _connectivityService.isConnected()
          ? failure
          : AttendanceExportFailure.offline;
    } catch (error, stackTrace) {
      _log(error, stackTrace);

      return failure;
    }
  }

  void _changeOptions(AttendanceExportOptions options) {
    if (state is AttendanceExportInProgress) return;

    _options = options.canBeFilteredIn(meeting)
        ? options
        : options.copyWith(studyYears: const {}, gender: Gender.any);
    _emitChoosing();
  }

  Future<void> _loadExportable() async {
    _hasLoadFailed = false;

    try {
      final (analysis, attendeeDemographicDays, roster) = await (
        _meetingsDao.getFullAttendanceAnalysis(meeting),
        _meetingsDao.getAttendeeDemographicDays(meeting),
        _rosterUnlessArchived(),
      ).wait;

      _exportable = ExportableAttendance(
        meeting: meeting,
        heldDays: analysis.heldDays,
        attendeeDemographicDays: attendeeDemographicDays,
        roster: roster,
        rights: _rights,
      );
    } catch (error, stackTrace) {
      _hasLoadFailed = true;
      _log(error, stackTrace);
    }

    if (!isClosed && state is AttendanceExportChoosing) _emitChoosing();
  }

  Future<List<MeetingRosterEntry>?> _rosterUnlessArchived() async {
    if (meeting.isArchived) return null;

    return _meetingsDao.getMeetingRoster(
      meetingId: meeting.id,
      groupByStudyYear: false,
      limit: _wholeRosterLimit,
    );
  }

  void _showFailure(AttendanceExportFailure failure) {
    switch (failure) {
      case AttendanceExportFailure.noAttendanceDays:
        _emitChoosing(const AttendanceExportWithoutDays());

      case AttendanceExportFailure.noMatchingPeople:
        _emitChoosing(
          AttendanceExportWithoutPeople(isFiltered: _options.isFiltered),
        );

      case AttendanceExportFailure.offline ||
          AttendanceExportFailure.timedOut ||
          AttendanceExportFailure.permissionDenied ||
          AttendanceExportFailure.unknown:
        emit(AttendanceExportFailed(options: _options, failure: failure));
    }
  }

  /// The server's [refusal] stands in for the forecast it proved wrong.
  void _emitChoosing([AttendanceExportForecast? refusal]) {
    _maybeTrackBlock();
    emit(
      AttendanceExportChoosing(
        options: _options,
        studyYears: _exportable?.studyYears ?? const [],
        heldDays: _exportable?.heldDays ?? const {},
        forecast: refusal ?? _forecast,
      ),
    );
  }

  void _maybeTrackBlock() {
    final forecast = _forecast;
    final isSameKindAsBefore = switch (state) {
      AttendanceExportChoosing(forecast: final previous) =>
        previous.runtimeType == forecast.runtimeType,
      _ => false,
    };
    if (forecast is! AttendanceExportBlocked || isSameKindAsBefore) return;

    _analyticsService.track(
      AttendanceExportBlock(
        meeting: meeting,
        options: _options,
        forecast: forecast,
      ),
    );
  }

  void _trackFinish(Duration duration, {AttendanceExportFailure? failure}) =>
      _analyticsService.track(
        AttendanceExportFinish(duration: duration, failure: failure),
      );

  void _log(Object error, StackTrace stackTrace) => unawaited(
    LoggingService.I.exception(
      LogRecord(error: error, stackTrace: stackTrace),
    ),
  );
}
