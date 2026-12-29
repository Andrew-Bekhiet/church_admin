import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/core/repos/feature_flags_repository.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_bloc.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/core_write_runner.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_member_outcome.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_member_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_supervision_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_user_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/encouragement_result.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/encouragement_skip_reason.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/level_and_part.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/level_update_result.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/future_pair_wait.dart';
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

  /// Whether the way to his rule shows on a page with or without progress.
  bool get offersRule => switch (state) {
    ServantMemberLoaded() ||
    ServantMemberUnlinked() ||
    ServantMemberLoadFailed() => true,
    ServantMemberLoading() ||
    ServantMemberComingSoon() ||
    ServantMemberNotSynced() ||
    ServantMemberFeatureDisabled() =>
      !_featureFlags.enableSpiritualNotebookGroupRules,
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
      case ServantMemberWithoutPage():
        emit(const ServantMemberLoading());
      case final ServantMemberLoaded page when page.outcome is RefreshFailed:
        emit(
          ServantMemberLoaded.from(page, writeOnItsWay: page.writeOnItsWay),
        );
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
        shown.mergedWith(read),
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
  }) async {
    final current = state;
    if (current is! ServantMemberLoaded) return;

    await _write<ServantMemberLoaded, EncouragementResult>(
      current,
      action: (#sendEncouragement, cohortId, personRef, text),
      start: (page) => ServantMemberLoaded.from(
        page,
        encouragementSent: false,
        writeOnItsWay: ServantMemberWrite.encouragement,
      ),
      write: (opId) => _supervisionApi.encourage(
        cohortId: cohortId,
        opId: opId,
        personRefs: [personRef],
        text: text,
      ),
      apply: (page, result) => result.sent.contains(personRef)
          ? ServantMemberLoaded.from(
              page,
              encouragementSent: true,
              outcome: const EncouragementSent(),
            )
          : ServantMemberLoaded.from(
              page,
              outcome: EncouragementSkipped(
                EncouragementSkipReason.maybeFromWire(
                  result.skippedReasons[personRef],
                ),
              ),
            ),
      fail: (page, error) => ServantMemberLoaded.from(
        page,
        outcome: EncouragementFailed(error),
      ),
    );
  }

  /// Sets his level, from his page whether or not he has activated the app.
  Future<void> setLevel(String personRef, LevelAndPart choice) async {
    switch (state) {
      case final ServantMemberLoaded current:
        await _saveLevel<ServantMemberLoaded>(
          current,
          personRef,
          choice,
          start: (page) => ServantMemberLoaded.from(
            page,
            writeOnItsWay: ServantMemberWrite.level,
          ),
          apply: (page, result) => ServantMemberLoaded.from(
            page,
            summary: page.summary.copyWith(
              level: result.level,
              part: result.part,
            ),
            outcome: LevelSaved(result.levelSince),
          ),
          fail: (page, error) => ServantMemberLoaded.from(
            page,
            canSetLevel: error is CoreForbiddenException ? false : null,
            outcome: LevelSaveFailed(error),
          ),
        );
      case final ServantMemberUnlinked current:
        await _saveLevel<ServantMemberUnlinked>(
          current,
          personRef,
          choice,
          start: (page) => ServantMemberUnlinked.from(
            page,
            writeOnItsWay: ServantMemberWrite.level,
          ),
          apply: (page, result) => ServantMemberUnlinked.from(
            page,
            levelAndPart: LevelAndPart(level: result.level, part: result.part),
            outcome: LevelSaved(result.levelSince),
          ),
          fail: (page, error) => ServantMemberUnlinked.from(
            page,
            canSetLevel: error is CoreForbiddenException ? false : null,
            outcome: LevelSaveFailed(error),
          ),
        );
      case ServantMemberLoading() ||
          ServantMemberComingSoon() ||
          ServantMemberNotSynced() ||
          ServantMemberFeatureDisabled() ||
          ServantMemberLoadFailed():
        return;
    }
  }

  Future<void> _saveLevel<P extends ServantMemberState>(
    P current,
    String personRef,
    LevelAndPart choice, {
    required P Function(P page) start,
    required P Function(P page, LevelUpdateResult result) apply,
    required P Function(P page, CoreApiException error) fail,
  }) => _write<P, LevelUpdateResult>(
    current,
    action: (#setLevel, personRef),
    content: (choice.level, choice.part),
    start: start,
    write: (opId) => _supervisionApi.setPersonLevel(
      personRef: personRef,
      opId: opId,
      level: choice.level,
      part: choice.part,
    ),
    apply: apply,
    fail: fail,
  );

  // Sends one write; a second waits until the first is answered.
  Future<void> _write<P extends ServantMemberState, T>(
    P current, {
    required Object action,
    required P Function(P page) start,
    required Future<T> Function(String opId) write,
    required P Function(P page, T result) apply,
    required P Function(P page, CoreApiException error) fail,
    Object? content,
  }) async {
    if (current.writeOnItsWay != null) return;
    if (!_featureFlags.enableSpiritualNotebookSupervision) {
      emit(const ServantMemberComingSoon());

      return;
    }
    emit(start(current));
    await runCoreWrite<T>(
      action: action,
      content: content,
      write: write,
      onSuccess: (result) => _recordAnswer<P>(apply(_pageNow(current), result)),
      onFailure: (error) => _recordAnswer<P>(fail(_pageNow(current), error)),
    );
  }

  // The page as it stands; [before] when it has been replaced.
  P _pageNow<P extends ServantMemberState>(P before) => switch (state) {
    final P page => page,
    _ => before,
  };

  ServantMemberState _recordAnswer<P extends ServantMemberState>(P answer) {
    _answeredWrites++;

    return state is P ? answer : state.withOutcome(answer.outcome);
  }

  Future<ServantMemberState> _fetch(String personRef) async {
    final summary = await _supervisionApi.getPersonSummary(personRef);
    if (!summary.linked) {
      return ServantMemberUnlinked(canSetLevel: _maySetLevel);
    }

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
