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
  int _loadSeq = 0;
  bool _isSavingLevel = false;

  /// What a level save does to a page that is read while it is on its way or
  /// while it was answered.
  ServantMemberLoaded Function(ServantMemberLoaded page)? _levelOnNextPage;

  ServantMemberCubit({
    this.uuid = const Uuid(),
    CoreSupervisionApi? supervisionApi,
    FeatureFlagsRepository? featureFlags,
  }) : _supervisionApi =
           supervisionApi ??
           globalProviderContainer.read(coreSupervisionApiProvider),
       _featureFlags = featureFlags ?? FeatureFlagsRepository.I,
       super(const ServantMemberLoading());

  Future<void> loadPerson(String personRef) async {
    final loadId = ++_loadSeq;
    if (!_isSavingLevel) _levelOnNextPage = null;
    if (!_featureFlags.enableSpiritualNotebookSupervision) {
      emit(const ServantMemberComingSoon());

      return;
    }
    emit(const ServantMemberLoading());
    final ServantMemberState next;
    try {
      next = await _fetch(personRef);
    } on CorePersonNotSyncedException {
      if (!isClosed && loadId == _loadSeq) emit(const ServantMemberNotSynced());

      return;
    } on CoreFeatureDisabledException {
      if (!isClosed && loadId == _loadSeq) {
        emit(const ServantMemberFeatureDisabled());
      }

      return;
    } on CoreApiException catch (error) {
      if (!isClosed && loadId == _loadSeq) emit(ServantMemberLoadFailed(error));

      return;
    }
    if (isClosed || loadId != _loadSeq) return;
    emit(switch (next) {
      final ServantMemberLoaded page => _levelOnNextPage?.call(page) ?? page,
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
    if (current is! ServantMemberLoaded ||
        current is ServantMemberEncouraging ||
        _isSavingLevel) {
      return;
    }
    if (!_featureFlags.enableSpiritualNotebookSupervision) {
      emit(const ServantMemberComingSoon());

      return;
    }
    final loaded = ServantMemberLoaded.from(current);
    emit(ServantMemberEncouraging.from(loaded));
    await runCoreWrite(
      action: (#sendEncouragement, cohortId, personRef),
      content: text,
      write: (opId) => _supervisionApi.encourage(
        cohortId: cohortId,
        opId: opId,
        personRefs: [personRef],
        text: text,
      ),
      onSuccess: (result) => switch (state) {
        final ServantMemberLoaded page when result.sent.contains(personRef) =>
          ServantMemberEncouraged.from(page),
        final ServantMemberLoaded page =>
          ServantMemberEncouragementSkipped.from(
            page,
            result.skippedReasons[personRef] ?? '',
          ),
        _ => null,
      },
      onFailure: (error) => switch (state) {
        final ServantMemberLoaded page => ServantMemberEncourageFailed.from(
          page,
          error,
        ),
        _ => null,
      },
    );
  }

  Future<void> setLevel(String personRef, LevelChoice choice) async {
    final current = state;
    if (current is! ServantMemberLoaded ||
        current is ServantMemberEncouraging ||
        _isSavingLevel) {
      return;
    }
    if (!_featureFlags.enableSpiritualNotebookSupervision) {
      emit(const ServantMemberComingSoon());

      return;
    }
    _isSavingLevel = true;
    _levelOnNextPage = ServantMemberLevelSaving.from;
    emit(ServantMemberLevelSaving.from(current));
    await runCoreWrite(
      action: (#setLevel, personRef),
      content: (choice.level, choice.part),
      write: (opId) => _supervisionApi.setPersonLevel(
        personRef: personRef,
        opId: opId,
        level: choice.level,
        part: choice.part,
      ),
      onSuccess: (result) => _answerLevel(
        (page) => ServantMemberLevelSaved.from(
          ServantMemberLoaded(
            summary: page.summary.copyWith(
              level: result.level,
              part: result.part,
            ),
            lastSevenDays: page.lastSevenDays,
            medals: page.medals,
            rule: page.rule,
          ),
          result.levelSince,
        ),
      ),
      onFailure: (error) => _answerLevel(
        (page) => ServantMemberLevelSaveFailed.from(page, error),
      ),
    );
  }

  /// The page as it stands with [answer] on it; null while none is shown.
  ServantMemberLoaded? _answerLevel(
    ServantMemberLoaded Function(ServantMemberLoaded page) answer,
  ) {
    _isSavingLevel = false;
    _levelOnNextPage = answer;

    return switch (state) {
      final ServantMemberLoaded page => answer(page),
      _ => null,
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
