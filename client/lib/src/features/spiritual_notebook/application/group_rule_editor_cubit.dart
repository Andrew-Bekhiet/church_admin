import 'dart:convert';

import 'package:church_admin/church_admin.dart';
import 'package:collection/collection.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

/// Writes «قانون جديد» for a class or a service, or a new version of one of
/// its rules («تعديل»), which updates the same rule.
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
         GroupRuleEditorState(
           draft: switch (rule) {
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

  void chooseMode(GroupRuleMode mode) {
    if (state.isSaving || mode == state.draft.mode) return;
    emit(state.copyWith(draft: state.draft.withMode(mode)));
  }

  /// Adds or takes off [audience]; one always stays.
  void toggleAudience(GroupAudience audience) {
    final draft = state.draft;
    if (state.isSaving ||
        draft is! NewGroupRuleDraft ||
        !draft.canChooseAudience) {
      return;
    }
    final current = draft.audiences;
    final audiences = GroupAudience.values
        .where(
          (shown) => shown == audience
              ? !current.contains(shown)
              : current.contains(shown),
        )
        .toList();
    if (audiences.isEmpty) return;
    emit(state.copyWith(draft: draft.copyWith(audiences: audiences)));
  }

  /// The first day: today or later; an edit, not before the rule's first day.
  void chooseStart(CairoDay day) {
    final draft = state.draft;
    if (state.isSaving || day.daysSince(draft.earliestStart) < 0) return;
    emit(state.copyWith(draft: draft.copyWith(startsOn: day)));
  }

  /// The last day, or open when [day] is null.
  void chooseEnd(CairoDay? day) {
    if (state.isSaving) return;
    emit(
      state.copyWith(draft: state.draft.copyWith(endsOn: () => day)),
    );
  }

  /// Puts [item] on [weekday], or takes it off that day only.
  void setItemEnabled(int weekday, RuleItem item, {required bool enabled}) =>
      _changeDay(
        weekday,
        (items) => [
          ...items.whereNot((held) => held.key == item.key),
          if (enabled) item,
        ],
      );

  /// The daily target of [item] on [weekday], from 1 up to its highest.
  void setTarget(int weekday, RuleItem item, int target) {
    if (target < 1) return;
    final bounded = switch (item.maxTarget) {
      final max? when target > max => max,
      _ => target,
    };
    _changeDay(
      weekday,
      (items) => [
        for (final held in items)
          if (held.key == item.key) held.copyWith(target: bounded) else held,
      ],
    );
  }

  /// «+ بند»: lists the item and puts it on every day of the week. A free
  /// item or a reading takes its key now, one no listed item has, and keeps
  /// it; a program item already listed stays once.
  void addItem(NewRuleItem newItem) {
    final draft = state.draft;
    final item = newItem.toRuleItemAmong(
      draft.items,
      newKeyHex: uuid.ruleItemKeyHex,
    );
    if (state.isSaving || draft.items.any((held) => held.key == item.key)) {
      return;
    }
    emit(
      state.copyWith(
        draft: draft.copyWith(
          items: [...draft.items, item],
          weekdays: [
            for (final day in draft.weekdays)
              RuleWeekday(weekday: day.weekday, items: [...day.items, item]),
          ],
        ),
      ),
    );
  }

  /// Reads the books «قراية من الكتاب» picks from, once.
  Future<void> loadBooks() async {
    if (state.books != null || state.isLoadingBooks) return;
    emit(state.withBooks(isLoading: true));
    try {
      final books = await _groupRulesApi.getBibleBooks();
      if (!isClosed) emit(state.withBooks(books: books));
    } on CoreApiException catch (error) {
      if (!isClosed) emit(state.withBooks(error: error));
    }
  }

  /// Sends the rule, or its new version. Saving the same draft again after
  /// a lost answer sends the same `op_id`; a changed draft gets a new one.
  Future<void> save() async {
    final draft = state.draft;
    if (state.isSaving || draft.problem != null) return;
    final weekdays = [
      for (final day in draft.weekdays)
        RuleWeekday(
          weekday: day.weekday,
          items: [
            for (final item in day.items)
              item.withReadingStart(draft.startsOn.wire),
          ],
        ),
    ];
    emit(state.copyWith(isSaving: true));
    await runCoreWrite<GroupRule>(
      action: (
        #save,
        jsonEncode({
          'mode': draft.mode.wireName,
          'audiences': [for (final a in draft.audiences) a.wireName],
          'starts_on': draft.startsOn.wire,
          'ends_on': draft.endsOn?.wire,
          'weekdays': [for (final day in weekdays) day.toWriteJson()],
        }),
      ),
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
      onSuccess: (saved) =>
          GroupRuleEditorSaved.from(state.copyWith(isSaving: false), saved),
      onFailure: (error) => GroupRuleEditorSaveFailed.from(
        state.copyWith(isSaving: false),
        error,
      ),
    );
  }

  void _changeDay(
    int weekday,
    List<RuleItem> Function(List<RuleItem> items) change,
  ) {
    if (state.isSaving) return;
    emit(
      state.copyWith(
        draft: state.draft.copyWith(
          weekdays: [
            for (final day in state.draft.weekdays)
              if (day.weekday == weekday)
                RuleWeekday(weekday: weekday, items: change(day.items))
              else
                day,
          ],
        ),
      ),
    );
  }
}
