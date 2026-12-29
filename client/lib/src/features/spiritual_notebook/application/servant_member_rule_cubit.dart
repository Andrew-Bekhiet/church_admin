import 'dart:convert';

import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/core/repos/feature_flags_repository.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_bloc.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/bible_books_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/core_write_runner.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_member_rule_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_own_rule_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_group_rules_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_supervision_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_user_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/new_rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item_edit.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/standing_questions_changes.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/uuid_rule_item_key.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

/// Reads and changes a cohort member's rule, as opposed to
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
  @override
  final Uuid uuid;

  bool get _mayUserSetRule => _role.canSetRuleOf(_cohort);

  /// `cohort` is the one the servant follows the person through.
  ServantMemberRuleCubit({
    required this._personRef,
    required this._cohort,
    this.uuid = const Uuid(),
    CoreSupervisionApi? supervisionApi,
    CoreGroupRulesApi? groupRulesApi,
    CoreUserRole? role,
    FeatureFlagsRepository? featureFlags,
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
          canSetRule: _mayUserSetRule,
          today: CairoDay.today(),
        ),
      );
    } on CoreApiException catch (error) {
      if (!isClosed) emit(ServantMemberRuleLoadFailed(error));
    }
  }

  void editItem(RuleItemEdit edit) =>
      _changeDraft((loaded) => _edited(loaded, edit));

  /// Puts [newItem] on its days. One that is new takes its key now, one no
  /// item of his rules has, and keeps it.
  void addItem(NewRuleItem newItem) =>
      _changeDraft((loaded) => _added(loaded, newItem));

  void takeQuestions(StandingQuestionsChanges changes) => _changeDraft(
    (loaded) => changes.written.fold(
      changes.edits.fold(loaded, _edited),
      _added,
    ),
  );

  ServantMemberRuleLoaded _added(
    ServantMemberRuleLoaded loaded,
    NewRuleItem newItem,
  ) {
    final item = newItem.toRuleItemAmong(
      [
        ...loaded.rule.offeredItems,
        ...loaded.rule.weekdays.expand((day) => day.items),
        ...?loaded.rule.upcoming?.weekdays.expand((day) => day.items),
        ...loaded.changes.edits.items,
      ],
      newKeyHex: uuid.ruleItemKeyHex,
    );

    return switch (newItem) {
      // A question is asked on the days chosen for it.
      NewQuestionItem(:final days) => _edited(loaded, SetRuleItem(item, days)),
      _ => loaded.withChanges(
        loaded.changes.withItemAdded(item, savedWeek: loaded.savedWeek),
      ),
    };
  }

  void chooseStart(CairoDay day) => _changeDraft((loaded) {
    final today = CairoDay.today();

    final seen = loaded.withToday(today);
    if (seen.latestStart case final latest? when day.daysSince(latest) > 0) {
      return seen;
    }

    return seen.withChanges(loaded.changes.startingOn(day, today: today));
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
    if (current is! ServantMemberRuleLoaded ||
        current is ServantMemberRuleWriting) {
      return;
    }
    final today = CairoDay.today();
    final seen = current.withToday(today);
    if (seen.versesOutsideDates != null) {
      emit(ServantMemberRuleSaveBlocked.from(seen.withoutSaveError()));

      return;
    }
    final effectiveDate = current.changes.firstDayFrom(today);
    final sent = current
        .withToday(today)
        .draft
        .withNewReadingsStartingOn(effectiveDate)
        .withSplitsStartingOn(effectiveDate)
        .weekdays;

    await _save(
      action: #saveRule,
      content: (
        effectiveDate,
        jsonEncode([for (final day in sent) day.toWriteJson()]),
      ),
      start: (loaded) => ServantMemberRuleSaving.from(
        loaded.withToday(today).withoutSaveError(),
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

  ServantMemberRuleLoaded _edited(
    ServantMemberRuleLoaded loaded,
    RuleItemEdit edit,
  ) => loaded.withChanges(
    loaded.changes.withEdit(edit, savedWeek: loaded.savedWeek),
  );

  void _changeDraft(
    ServantMemberRuleLoaded Function(ServantMemberRuleLoaded loaded) change,
  ) {
    final current = state;
    if (isClosed ||
        current is! ServantMemberRuleLoaded ||
        current is ServantMemberRuleWriting ||
        !current.canSetRule) {
      return;
    }
    emit(change(current));
  }

  // Sends one change; a second waits until the first is answered. A 403 takes
  // the editing away.
  Future<void> _save<T>({
    required Object action,
    required Object content,
    required ServantMemberRuleWriting Function(ServantMemberRuleLoaded loaded)
    start,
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
        current is ServantMemberRuleWriting ||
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

  // The rule as it stands now, books read meanwhile included; [before]
  // when the screen has moved on.
  ServantMemberRuleLoaded _loadedNow(ServantMemberRuleLoaded before) =>
      switch (state) {
        final ServantMemberRuleLoaded loaded => ServantMemberRuleLoaded.from(
          loaded,
        ),
        _ => ServantMemberRuleLoaded.from(before),
      };
}
