import 'dart:convert';

import 'package:church_admin/church_admin.dart';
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
