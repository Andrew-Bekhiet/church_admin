import 'dart:convert';

import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/bible_books_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/core_write_runner.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/group_rule_editor_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_group_rules_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_audience.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_draft.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_mode.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/new_rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item_edit.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/standing_questions_changes.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/uuid_rule_item_key.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

class GroupRuleEditorCubit extends Cubit<GroupRuleEditorState>
    with CoreWriteRunner<GroupRuleEditorState> {
  final CoreGroupRulesApi _groupRulesApi;
  final CoreCohort _cohort;
  @override
  final Uuid uuid;

  /// [offered] are the program items a rule on the cohort may hold, as the
  /// Core lists them with its rules.
  GroupRuleEditorCubit({
    required this._cohort,
    required List<RuleItem> offered,
    this.uuid = const Uuid(),
    GroupRule? rule,
    CoreGroupRulesApi? groupRulesApi,
  }) : _groupRulesApi =
           groupRulesApi ??
           globalProviderContainer.read(coreGroupRulesApiProvider),
       super(
         GroupRuleEditorEditing.opening(
           switch (rule) {
             null => NewGroupRuleDraft.forCohort(
               _cohort,
               today: CairoDay.today(),
               programItems: offered,
             ),
             final rule => EditedGroupRuleDraft.of(
               rule,
               today: CairoDay.today(),
               programItems: offered,
             ),
           },
         ),
       );

  void chooseMode(GroupRuleMode mode) => _changeDraft(
    (draft) => mode == draft.mode ? draft : draft.withMode(mode),
  );

  void toggleAudience(GroupAudience audience) =>
      _changeDraft((draft) => draft.withAudienceToggled(audience));

  void chooseStart(CairoDay day) =>
      _changeDraft((draft) => draft.startingOn(day));

  void chooseEnd(CairoDay? day) =>
      _changeDraft((draft) => draft.copyWith(endsOn: () => day));

  void editItem(RuleItemEdit edit) =>
      _changeDraft((draft) => draft.withItemEdit(edit));

  void addItem(NewRuleItem newItem) =>
      _changeDraft((draft) => _added(draft, newItem));

  void takeQuestions(StandingQuestionsChanges changes) => _changeDraft(
    (draft) => changes.written.fold(
      changes.edits.fold(
        draft,
        (edited, edit) => edited.withItemEdit(edit),
      ),
      _added,
    ),
  );

  GroupRuleDraft _added(GroupRuleDraft draft, NewRuleItem newItem) =>
      draft.withItemAdded(
        newItem.toRuleItemAmong(
          draft.listedItems,
          newKeyHex: uuid.ruleItemKeyHex,
        ),
        days: newItem.days,
      );

  Future<void> loadBooks() async {
    if (!state.bibleBooks.needsLoading) return;
    emit(state.withBooks(const BibleBooksLoading()));
    BibleBooksState read;
    try {
      read = BibleBooksLoaded(await _groupRulesApi.getBibleBooks());
    } on CoreApiException catch (error) {
      read = BibleBooksFailed(error);
    }
    if (!isClosed) emit(state.withBooks(read));
  }

  /// Before the save is asked about: the draft moves to today.
  void showWhatStopsSaving() {
    if (isClosed || !state.acceptsEdits) return;
    _moveToToday();
    emit(state.editedWith(showsProblem: true));
  }

  Future<void> save() async {
    if (!state.acceptsEdits) return;
    // Midnight may have passed while the question stood.
    _moveToToday();
    final draft = state.draft;
    if (draft.problem != null) return;
    final weekdays = draft.week
        .withNewReadingsStartingOn(draft.startsOn)
        .withSplitsStartingOn(draft.startsOn)
        .weekdays;
    emit(GroupRuleEditorSaving.from(state));
    final written = jsonEncode({
      'mode': draft.mode.wireName,
      'audiences': [for (final a in draft.audiences) a.wireName],
      'starts_on': draft.startsOn.wire,
      'ends_on': draft.endsOn?.wire,
      'weekdays': [for (final day in weekdays) day.toWriteJson()],
    });
    await runCoreWrite<GroupRule>(
      action: switch (draft) {
        NewGroupRuleDraft() => (#create, written),
        EditedGroupRuleDraft() => #saveEdit,
      },
      content: written,
      write: (opId) => switch (draft) {
        NewGroupRuleDraft() => _groupRulesApi.createCohortRule(
          cohortId: _cohort.id,
          opId: opId,
          audiences: draft.audiences,
          mode: draft.mode,
          startsOn: draft.startsOn.wire,
          endsOn: draft.endsOn?.wire,
          weekdays: weekdays,
        ),
        EditedGroupRuleDraft(:final rule) => _groupRulesApi.editCohortRule(
          cohortId: _cohort.id,
          ruleId: rule.id,
          opId: opId,
          effectiveDate: draft.startsOn.wire,
          weekdays: weekdays,
          endsOn: draft.endsOnChange,
          mode: draft.mode,
        ),
      },
      onSuccess: (saved) => GroupRuleEditorSaved.from(state, saved),
      onFailure: (error) => GroupRuleEditorSaveFailed.from(state, error),
    );
  }

  void _moveToToday() {
    final today = CairoDay.today();
    if (state.draft.today != today) emit(state.withToday(today));
  }

  void _changeDraft(GroupRuleDraft Function(GroupRuleDraft draft) change) {
    if (isClosed || !state.acceptsEdits) return;
    final draft = change(state.draft);
    if (draft == state.draft) return;
    emit(state.editedWith(draft: draft));
  }
}
