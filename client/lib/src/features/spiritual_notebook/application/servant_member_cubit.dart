import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

/// One cohort member's notebook as his servant sees it: progress only, read
/// when the servant opens his page. Nothing reaches the Core while follow-up is
/// off (`spiritual_notebook_supervision`).
class ServantMemberCubit extends Cubit<ServantMemberState>
    with CoreWriteRunner<ServantMemberState> {
  static const _lastSevenDaysSpan = 6;

  final CoreSupervisionApi _supervisionApi;
  final FeatureFlagsRepository _featureFlags;
  @override
  final Uuid uuid;
  final CoreCohort? _cohort;
  final CoreUserRole? _role;
  int _loadSeq = 0;
  int _answeredWrites = 0;

  bool get _maySetLevel => switch (_cohort) {
    final cohort? =>
      (_role ?? CoreUserRole.of(AuthBloc.I.currentUserData)).canSetRuleOf(
        cohort,
      ),
    null => false,
  };

  /// `cohort` is the one the servant follows him through; without it no level
  /// is offered.
  ServantMemberCubit({
    this.uuid = const Uuid(),
    this._cohort,
    this._role,
    CoreSupervisionApi? supervisionApi,
    FeatureFlagsRepository? featureFlags,
  }) : _supervisionApi =
           supervisionApi ??
           globalProviderContainer.read(coreSupervisionApiProvider),
       _featureFlags = featureFlags ?? FeatureFlagsRepository.I,
       super(const ServantMemberLoading());

  /// Reads his page; one already shown stays while it is read again.
  Future<void> loadPerson(String personRef) async {
    final loadId = ++_loadSeq;
    if (!_featureFlags.enableSpiritualNotebookSupervision) {
      emit(const ServantMemberComingSoon());

      return;
    }
    switch (state) {
      case ServantMemberAway():
        emit(const ServantMemberLoading());
      case final ServantMemberLoaded page when page.refreshError != null:
        emit(ServantMemberLoaded.from(page));
      case ServantMemberLoaded():
    }
    final answeredBefore = _answeredWrites;
    ServantMemberState next;
    try {
      next = await _fetch(personRef);
    } on CorePersonNotSyncedException {
      next = const ServantMemberNotSynced();
    } on CoreFeatureDisabledException {
      next = const ServantMemberFeatureDisabled();
    } on CoreApiException catch (error) {
      next = ServantMemberLoadFailed(error);
    }
    if (isClosed || loadId != _loadSeq) return;
    // A write answered meanwhile overtook this read: it may hold what was
    // there before.
    if (_answeredWrites != answeredBefore) return loadPerson(personRef);
    emit(switch ((state, next)) {
      (final ServantMemberLoaded shown, final ServantMemberLoaded read) =>
        shown.readAgain(read),
      (
        final ServantMemberLoaded shown,
        ServantMemberLoadFailed(:final error),
      )
          when error is! CoreForbiddenException &&
              error is! CoreNotFoundException =>
        shown.withRefreshError(error),
      _ => next,
    });
  }

  /// Reads his rule again, as after its screen changed it; the shown rule
  /// stays when it cannot be read. Nothing is read while group rules are
  /// off: the page then shows no rule.
  Future<void> reloadRule(String personRef) async {
    if (state is! ServantMemberLoaded ||
        !_featureFlags.enableSpiritualNotebookGroupRules) {
      return;
    }
    final rule = await _tryReadRule(personRef);
    if (isClosed || rule == null) return;
    if (state case final ServantMemberLoaded loaded) {
      emit(loaded.withRule(rule));
    }
  }

  /// One day of his notebook; null when it cannot be read or follow-up is
  /// off.
  Future<DayView?> tryFetchPersonDay(String personRef, String day) async {
    if (!_featureFlags.enableSpiritualNotebookSupervision) return null;
    try {
      return await _supervisionApi.getPersonDay(personRef, day);
    } on CoreApiException {
      return null;
    }
  }

  /// Sends him an encouragement through [cohortId], with [text] or the stage's
  /// template when [text] is empty.
  Future<void> sendEncouragement({
    required String cohortId,
    required String personRef,
    String? text,
  }) => _write(
    action: (#sendEncouragement, cohortId, personRef, text),
    start: ServantMemberEncouraging.from,
    write: (opId) => _supervisionApi.encourage(
      cohortId: cohortId,
      opId: opId,
      personRefs: [personRef],
      text: text,
    ),
    apply: (page, result) => result.sent.contains(personRef)
        ? ServantMemberEncouraged.from(page)
        : ServantMemberEncouragementSkipped.from(
            page,
            result.skippedReasons[personRef] ?? '',
          ),
    fail: ServantMemberEncourageFailed.from,
  );

  Future<void> setLevel(String personRef, LevelChoice choice) => _write(
    action: (#setLevel, personRef),
    content: (choice.level, choice.part),
    start: ServantMemberLevelSaving.from,
    write: (opId) => _supervisionApi.setPersonLevel(
      personRef: personRef,
      opId: opId,
      level: choice.level,
      part: choice.part,
    ),
    apply: (page, result) => ServantMemberLevelSaved.from(
      ServantMemberLoaded.from(
        page,
        summary: page.summary.copyWith(level: result.level, part: result.part),
      ),
      result.levelSince,
    ),
    fail: ServantMemberLevelSaveFailed.from,
  );

  /// Sends one write; a second waits until the first is answered.
  Future<void> _write<T>({
    required Object action,
    required ServantMemberWriting Function(ServantMemberLoaded page) start,
    required Future<T> Function(String opId) write,
    required ServantMemberLoaded Function(ServantMemberLoaded page, T result)
    apply,
    required ServantMemberLoaded Function(
      ServantMemberLoaded page,
      CoreApiException error,
    )
    fail,
    Object? content,
  }) async {
    final current = state;
    if (current is! ServantMemberLoaded || current is ServantMemberWriting) {
      return;
    }
    if (!_featureFlags.enableSpiritualNotebookSupervision) {
      emit(const ServantMemberComingSoon());

      return;
    }
    emit(start(current));
    await runCoreWrite<T>(
      action: action,
      content: content,
      write: write,
      onSuccess: (result) => _answered(apply(_pageNow(current), result)),
      onFailure: (error) => _answered(fail(_pageNow(current), error)),
    );
  }

  /// The page as it stands; [before] when it has been replaced.
  ServantMemberLoaded _pageNow(ServantMemberLoaded before) => switch (state) {
    final ServantMemberLoaded page => page,
    ServantMemberAway() => before,
  };

  ServantMemberState _answered(ServantMemberLoaded answer) {
    _answeredWrites++;

    return switch (state) {
      ServantMemberLoaded() => answer,
      final ServantMemberAway away => away.withAnswered(answer),
    };
  }

  Future<ServantMemberState> _fetch(String personRef) async {
    final summary = await _supervisionApi.getPersonSummary(personRef);
    if (!summary.linked) return const ServantMemberUnlinked();

    // His rule only words «قانونه الروحي», which shows with group rules on;
    // the page shows without it.
    final ruleRead = _featureFlags.enableSpiritualNotebookGroupRules
        ? _tryReadRule(personRef)
        : Future<RuleView?>.value();
    final today = CairoDay.today();
    final (lastSevenDays, medals) = await (
      _supervisionApi.getPersonDayRange(
        personRef,
        from: today.plusDays(-_lastSevenDaysSpan).wire,
        to: today.wire,
      ),
      _supervisionApi.getPersonMedals(personRef),
    ).waitRethrowingFirstError();

    return ServantMemberLoaded(
      summary: summary,
      lastSevenDays: lastSevenDays,
      medals: medals,
      canSetLevel: _maySetLevel,
      rule: await ruleRead,
    );
  }

  Future<RuleView?> _tryReadRule(String personRef) async {
    try {
      return await _supervisionApi.getPersonRule(personRef);
    } on CoreApiException {
      return null;
    }
  }
}
