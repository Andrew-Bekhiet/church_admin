import 'dart:convert';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

/// Reads and changes a cohort member's rule and level, as opposed to
/// [ServantOwnRuleCubit], the servant's own rule. Nothing reaches the Core
/// while follow-up is off (`spiritual_notebook_supervision`).
class ServantMemberRuleCubit extends Cubit<ServantMemberRuleState>
    with CoreWriteRunner<ServantMemberRuleState> {
  final CoreSupervisionApi _supervisionApi;
  final CoreGroupRulesApi _groupRulesApi;
  final FeatureFlagsRepository _featureFlags;
  final String _personRef;
  final CoreUserRole _role;
  final CoreCohort _cohort;
  final int? _level;
  final int? _part;
  @override
  final Uuid uuid;

  /// A servants cohort's rules are the priest's alone; elsewhere `set_rule` on
  /// the cohort is needed.
  bool get _mayUserSetRule => _cohort.isServantsCohort
      ? _role.isPriest
      : _role.can(CoreServantPermission.setRule, _cohort);

  /// `cohort` is the one the servant follows the person through; `level`
  /// and `part` are the person's as last read.
  ServantMemberRuleCubit({
    required this._personRef,
    required this._cohort,
    this.uuid = const Uuid(),
    CoreSupervisionApi? supervisionApi,
    CoreGroupRulesApi? groupRulesApi,
    CoreUserRole? role,
    FeatureFlagsRepository? featureFlags,
    this._level,
    this._part,
  }) : _supervisionApi =
           supervisionApi ??
           globalProviderContainer.read(coreSupervisionApiProvider),
       _groupRulesApi =
           groupRulesApi ??
           globalProviderContainer.read(coreGroupRulesApiProvider),
       _role = role ?? CoreUserRole.of(AuthBloc.I.currentUserData),
       _featureFlags = featureFlags ?? FeatureFlagsRepository.I,
       super(const ServantMemberRuleLoading());

  Future<void> loadRule() async {
    if (!_featureFlags.enableSpiritualNotebookSupervision) {
      emit(const ServantMemberRuleComingSoon());

      return;
    }
    emit(const ServantMemberRuleLoading());
    try {
      final rule = await _supervisionApi.getPersonRule(_personRef);
      if (isClosed) return;
      emit(
        ServantMemberRuleLoaded(
          rule: rule,
          level: _level,
          part: _part,
          canSetRule: _mayUserSetRule,
          today: CairoDay.today(),
        ),
      );
    } on CoreApiException catch (error) {
      if (!isClosed) emit(ServantMemberRuleLoadFailed(error));
    }
  }

  void editItem(RuleItem item, RuleItemEdit edit) =>
      _changeDraft((loaded) => _edited(loaded, item, edit));

  /// Puts [newItem] on every day of the week. A free item or a reading takes
  /// its key now, one no item of his rules has, and keeps it.
  void addItem(NewRuleItem newItem) => _changeDraft((loaded) {
    final item = newItem.toRuleItemAmong(
      [
        ...loaded.rule.offeredItems,
        ...loaded.rule.weekdays.expand((day) => day.items),
        ...?loaded.rule.upcoming?.weekdays.expand((day) => day.items),
        ...loaded.changes.edits.items,
      ],
      newKeyHex: uuid.ruleItemKeyHex,
    );

    return _edited(loaded, item, SetRuleItemDays(WeekdaySet.everyDay.days));
  });

  void chooseStart(CairoDay day) => _changeDraft((loaded) {
    final today = CairoDay.today();

    return loaded
        .seenOn(today)
        .withChanges(loaded.changes.startingOn(day, today: today));
  });

  /// Reads the books «قراية من الكتاب» picks from, once.
  Future<void> loadBooks() async {
    final current = state;
    if (current is! ServantMemberRuleLoaded ||
        !current.bibleBooks.needsLoading) {
      return;
    }
    emit(current.withBooks(const BibleBooksLoading()));
    BibleBooksState read;
    try {
      read = BibleBooksLoaded(await _groupRulesApi.getBibleBooks());
    } on CoreApiException catch (error) {
      read = BibleBooksFailed(error);
    }
    if (state case final ServantMemberRuleLoaded loaded when !isClosed) {
      emit(loaded.withBooks(read));
    }
  }

  Future<void> saveRule() async {
    final current = state;
    if (current is! ServantMemberRuleLoaded) return;
    final today = CairoDay.today();
    final effectiveDate = current.changes.firstDayFrom(today);
    final sent = current
        .seenOn(today)
        .draft
        .withReadingsStartingOn(effectiveDate)
        .weekdays;

    await _save(
      action: #saveRule,
      content: (
        effectiveDate,
        jsonEncode([for (final day in sent) day.toWriteJson()]),
      ),
      start: (loaded) => ServantMemberRuleSaving.from(
        loaded.seenOn(today).withoutSaveError(),
      ),
      write: (opId) => _supervisionApi.setPersonRule(
        personRef: _personRef,
        opId: opId,
        effectiveDate: effectiveDate.wire,
        weekdays: sent,
      ),
      apply: (loaded, rule) =>
          ServantMemberRuleSaved.from(loaded.withSavedRule(rule)),
      fail: ServantMemberRuleSaveFailed.from,
    );
  }

  Future<void> setLevel({required int level, required int part}) => _save(
    action: #setLevel,
    content: (level, part),
    start: ServantMemberRuleLevelSaving.from,
    write: (opId) => _supervisionApi.setPersonLevel(
      personRef: _personRef,
      opId: opId,
      level: level,
      part: part,
    ),
    apply: (loaded, result) => ServantMemberRuleLevelSaved.from(
      loaded.copyWith(level: result.level, part: result.part),
      result.levelSince,
    ),
    fail: ServantMemberRuleLevelSaveFailed.from,
  );

  ServantMemberRuleLoaded _edited(
    ServantMemberRuleLoaded loaded,
    RuleItem item,
    RuleItemEdit edit,
  ) => loaded.withChanges(
    loaded.changes.withEdit(item, edit, saved: loaded.savedWeek),
  );

  void _changeDraft(
    ServantMemberRuleLoaded Function(ServantMemberRuleLoaded loaded) change,
  ) {
    final current = state;
    if (isClosed ||
        current is! ServantMemberRuleLoaded ||
        current is ServantMemberSaving ||
        !current.canSetRule) {
      return;
    }
    emit(change(current));
  }

  /// Sends one change; a second waits until the first is answered. A 403 takes
  /// the editing away.
  Future<void> _save<T>({
    required Object action,
    required Object content,
    required ServantMemberSaving Function(ServantMemberRuleLoaded loaded) start,
    required Future<T> Function(String opId) write,
    required ServantMemberRuleState Function(
      ServantMemberRuleLoaded loaded,
      T result,
    )
    apply,
    required ServantMemberRuleState Function(
      ServantMemberRuleLoaded loaded,
      CoreApiException error,
    )
    fail,
  }) async {
    final current = state;
    if (current is! ServantMemberRuleLoaded ||
        current is ServantMemberSaving ||
        !current.canSetRule) {
      return;
    }
    if (!_featureFlags.enableSpiritualNotebookSupervision) {
      emit(const ServantMemberRuleComingSoon());

      return;
    }
    emit(start(current));
    await runCoreWrite<T>(
      action: action,
      content: content,
      write: write,
      onSuccess: (result) => apply(_loadedNow(current), result),
      onFailure: (error) {
        final loaded = _loadedNow(current);

        return fail(
          error is CoreForbiddenException ? loaded.withoutEditing() : loaded,
          error,
        );
      },
    );
  }

  /// The rule as it stands now, books read meanwhile included; [before]
  /// when the screen has moved on.
  ServantMemberRuleLoaded _loadedNow(ServantMemberRuleLoaded before) =>
      switch (state) {
        final ServantMemberRuleLoaded loaded => ServantMemberRuleLoaded.from(
          loaded,
        ),
        _ => ServantMemberRuleLoaded.from(before),
      };
}
