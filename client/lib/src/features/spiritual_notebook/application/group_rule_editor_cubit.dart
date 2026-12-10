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
  /// Core lists them with its rules. An older Core does not send them; then
  /// they are those of the servant's own program.
  GroupRuleEditorCubit({
    required this._cohort,
    this.uuid = const Uuid(),
    GroupRule? rule,
    List<RuleItem>? offered,
    CoreGroupRulesApi? groupRulesApi,
  }) : _groupRulesApi =
           groupRulesApi ??
           globalProviderContainer.read(coreGroupRulesApiProvider),
       super(
         GroupRuleEditorState.opening(
           cohort: _cohort,
           rule: rule,
           today: CairoDay.today(),
           programItems:
               offered ??
               [
                 for (final def
                     in SpiritualNotebookBootstrapCubit
                             .I
                             .state
                             .program
                             ?.items ??
                         const <ProgramItemDef>[])
                   def.ruleItem,
               ],
         ),
       );

  /// «زوّد بنود» or «قانون كامل». A new rule starts again from what that kind
  /// starts with, keeping the free items and readings. An edit keeps its
  /// free items and readings: turned into «قانون كامل», it gains the program
  /// items each day lacks, as a new rule has them; turned into «زوّد بنود»,
  /// it drops the program items at no more than the program's target, which
  /// add nothing, and keeps those it raised.
  void chooseMode(GroupRuleMode mode) {
    if (state.isSaving || mode == state.mode) return;
    final programKeys = {for (final item in state.programItems) item.key};
    switch ((mode, state.isNew)) {
      case (GroupRuleMode.add, false):
        final weekdays = [
          for (final day in state.weekdays)
            RuleWeekday(
              weekday: day.weekday,
              items: [...day.items.whereNot(_addsNothing)],
            ),
        ];
        emit(
          state.copyWith(
            mode: mode,
            items: [
              for (final item in state.items)
                if (!programKeys.contains(item.key) ||
                    weekdays.any(
                      (day) => day.items.any((held) => held.key == item.key),
                    ))
                  item,
            ],
            weekdays: weekdays,
          ),
        );

      case (GroupRuleMode.add, true):
        emit(
          state.copyWith(
            mode: mode,
            items: [
              ...state.items.whereNot((item) => programKeys.contains(item.key)),
            ],
            weekdays: [
              for (final day in state.weekdays)
                RuleWeekday(
                  weekday: day.weekday,
                  items: [
                    ...day.items.whereNot(
                      (item) => programKeys.contains(item.key),
                    ),
                  ],
                ),
            ],
          ),
        );

      case (GroupRuleMode.replace, true):
        emit(
          state.copyWith(
            mode: mode,
            items: [
              ...state.programItems,
              ...state.items.whereNot((item) => programKeys.contains(item.key)),
            ],
            weekdays: [
              for (final day in state.weekdays)
                RuleWeekday(
                  weekday: day.weekday,
                  items: [
                    ...state.programItems,
                    ...day.items.whereNot(
                      (item) => programKeys.contains(item.key),
                    ),
                  ],
                ),
            ],
          ),
        );

      case (GroupRuleMode.replace, false):
        emit(
          state.copyWith(
            mode: mode,
            items: [...state.items, ..._lacking(state.items)],
            weekdays: [
              for (final day in state.weekdays)
                RuleWeekday(
                  weekday: day.weekday,
                  items: [...day.items, ..._lacking(day.items)],
                ),
            ],
          ),
        );
    }
  }

  /// Whether [item] is a program item at no more than the program's target:
  /// in «زوّد بنود» it adds nothing a member does not have already.
  bool _addsNothing(RuleItem item) => state.programItems.any(
    (offered) => offered.key == item.key && item.target <= offered.target,
  );

  /// The program items [items] lack.
  List<RuleItem> _lacking(List<RuleItem> items) => state.programItems
      .whereNot((offered) => items.any((item) => item.key == offered.key))
      .toList();

  /// «لمين»: adds or takes off [audience]; one always stays.
  void toggleAudience(GroupAudience audience) {
    final current = state.audiences;
    final audiences = GroupAudience.values
        .where(
          (shown) => shown == audience
              ? !current.contains(shown)
              : current.contains(shown),
        )
        .toList();
    if (!state.canChooseAudience || state.isSaving || audiences.isEmpty) {
      return;
    }
    emit(state.copyWith(audiences: audiences));
  }

  /// «يبدأ من»: today or a later day; an edit, not before the rule's first
  /// day.
  void chooseStart(CairoDay day) {
    if (state.isSaving || day.daysSince(state.earliestStart) < 0) return;
    emit(state.copyWith(startsOn: day));
  }

  /// «لحد»: a last day, or open when [day] is null.
  void chooseEnd(CairoDay? day) {
    if (state.isSaving) return;
    emit(state.withEndsOn(day));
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
    final item = newItem.toRuleItemAmong(
      state.items,
      newKeyHex: uuid.ruleItemKeyHex,
    );
    if (state.isSaving || state.items.any((held) => held.key == item.key)) {
      return;
    }
    emit(
      state.copyWith(
        items: [...state.items, item],
        weekdays: [
          for (final day in state.weekdays)
            RuleWeekday(weekday: day.weekday, items: [...day.items, item]),
        ],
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
    final draft = state;
    if (draft.isSaving || draft.problem != null) return;
    final rule = draft.rule;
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
    emit(draft.copyWith(isSaving: true));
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
      write: (opId) => switch (rule) {
        null => _groupRulesApi.createCohortRule(
          cohortId: _cohort.id,
          opId: opId,
          audiences: draft.audiences,
          mode: draft.mode,
          startsOn: draft.startsOn.wire,
          endsOn: draft.endsOn?.wire,
          weekdays: weekdays,
        ),
        final rule => _groupRulesApi.editCohortRule(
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
        weekdays: [
          for (final day in state.weekdays)
            if (day.weekday == weekday)
              RuleWeekday(weekday: weekday, items: change(day.items))
            else
              day,
        ],
      ),
    );
  }
}
