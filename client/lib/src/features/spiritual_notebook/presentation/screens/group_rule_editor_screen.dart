import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// «قانون جديد» for a class or a service, or «تعديل القانون», which updates
/// the same rule from a day on. Saving asks «هيوصل لـ …» first.
class GroupRuleEditorScreen extends StatefulWidget {
  final CoreCohort cohort;

  /// The rule to edit; none for a new rule.
  final GroupRule? rule;

  /// The program items a rule on the cohort may hold, as the Core lists
  /// them with its rules; none from an older Core, and then the servant's
  /// own program gives them.
  final List<RuleItem>? offered;

  /// Called with the rule the Core saved; the route closes the editor with
  /// it.
  final ValueChanged<GroupRule> onSaved;

  const GroupRuleEditorScreen({
    required this.cohort,
    required this.onSaved,
    this.rule,
    this.offered,
    super.key,
  });

  @override
  State<GroupRuleEditorScreen> createState() => _GroupRuleEditorScreenState();
}

class _GroupRuleEditorScreenState extends State<GroupRuleEditorScreen> {
  static const String _locale = 'ar_EG';

  /// How far ahead a first or last day may be picked.
  static const int _horizonDays = 730;

  late final GroupRuleEditorCubit _cubit = GroupRuleEditorCubit(
    cohort: widget.cohort,
    rule: widget.rule,
    offered: widget.offered,
  );
  late int _selectedWeekday = _cubit.state.today.weekday;

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _cubit,
      child: BlocConsumer<GroupRuleEditorCubit, GroupRuleEditorState>(
        listener: _reportOutcome,
        builder: (context, state) => Scaffold(
          appBar: AppBar(
            title: Text(state.isNew ? 'قانون جديد' : 'تعديل القانون'),
          ),
          body: GroupRuleEditorView(
            key: GroupRuleEditorScreenKeys.content,
            state: state,
            selectedWeekday: _selectedWeekday,
            onWeekdaySelected: (day) => setState(() => _selectedWeekday = day),
            onPickStart: () => unawaited(_pickStart(context, state)),
            onPickEnd: () => unawaited(_pickEnd(context, state)),
            onAddItem: () => unawaited(_addItem(context)),
            onSave: () => unawaited(_save(context, state)),
          ),
        ),
      ),
    );
  }

  void _reportOutcome(BuildContext context, GroupRuleEditorState state) {
    switch (state) {
      case GroupRuleEditorSaved(:final saved):
        widget.onSaved(saved);

      case GroupRuleEditorSaveFailed(error: CoreFeatureDisabledException()):
        _showMessage(context, CohortRulesScreen.featureOffMessage);

      case GroupRuleEditorSaveFailed(:final error):
        _showMessage(context, error.userMessage);

      case _:
        return;
    }
  }

  void _showMessage(BuildContext context, String message) =>
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message, key: GroupRuleEditorScreenKeys.outcome),
        ),
      );

  Future<void> _pickStart(
    BuildContext context,
    GroupRuleEditorState state,
  ) async {
    final picked = await _pickDay(
      context,
      first: state.earliestStart,
      initial: state.startsOn,
    );
    if (picked != null) _cubit.chooseStart(picked);
  }

  Future<void> _pickEnd(
    BuildContext context,
    GroupRuleEditorState state,
  ) async {
    final picked = await _pickDay(
      context,
      first: state.startsOn,
      initial: state.endsOn ?? state.startsOn,
    );
    if (picked != null) _cubit.chooseEnd(picked);
  }

  Future<CairoDay?> _pickDay(
    BuildContext context, {
    required CairoDay first,
    required CairoDay initial,
  }) async {
    final last = first.plusDays(_horizonDays);
    final start = initial.daysSince(first) < 0 ? first : initial;
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(start.year, start.month, start.day),
      firstDate: DateTime(first.year, first.month, first.day),
      lastDate: DateTime(last.year, last.month, last.day),
    );

    return switch (picked) {
      final picked? => CairoDay(
        year: picked.year,
        month: picked.month,
        day: picked.day,
      ),
      null => null,
    };
  }

  Future<void> _addItem(BuildContext context) async {
    final item = await showModalBottomSheet<NewRuleItem>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) =>
          BlocBuilder<GroupRuleEditorCubit, GroupRuleEditorState>(
            bloc: _cubit,
            builder: (context, state) => AddRuleItemSheet(
              programItems: state.programItemsToAdd,
              books: state.books,
              booksFailed: state.booksError != null,
              onLoadBooks: () => unawaited(_cubit.loadBooks()),
            ),
          ),
    );
    if (item != null) _cubit.addItem(item);
  }

  Future<void> _save(BuildContext context, GroupRuleEditorState state) async {
    if (state.problem case final problem?) {
      _showMessage(context, problem.message);

      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => ConfirmationDialog(
        title: _reachInWords(state),
        explanation: state.becomesFullRule ? 'ده هيبقى قانونهم كله.' : null,
        confirmLabel: 'حفظ',
        cancelLabel: 'رجوع',
      ),
    );
    if (confirmed != true || !context.mounted) return;

    await _cubit.save();
  }

  /// «هيوصل لـ ٢٨ مخدوم» from the rule's `reaches`; for a new rule, or one
  /// that reaches nobody today, the cohort as a whole («هيوصل للفصل كله»).
  String _reachInWords(GroupRuleEditorState state) {
    final servants = state.audiences.contains(GroupAudience.servants);
    final members = state.audiences.contains(GroupAudience.members);
    final reaches = state.rule?.reaches ?? 0;
    if (reaches > 0) {
      final (one, few) = switch ((members, servants)) {
        (true, true) => ('شخص', 'أشخاص'),
        (false, true) => ('خادم', 'خدام'),
        _ => ('مخدوم', 'مخدومين'),
      };
      final noun = Intl.plural(
        reaches,
        one: one,
        two: few,
        few: few,
        other: one,
        locale: _locale,
      );

      return 'هيوصل لـ ${reaches.inArabicDigits} $noun';
    }

    return switch ((members, servants, widget.cohort.kind)) {
      (true, true, _) => 'هيوصل للمخدومين والخدام',
      (false, true, _) => 'هيوصل لكل الخدام',
      (_, _, CoreCohortKind.service) => 'هيوصل للخدمة كلها',
      _ => 'هيوصل للفصل كله',
    };
  }

  @override
  void dispose() {
    unawaited(_cubit.close());

    super.dispose();
  }
}

abstract final class GroupRuleEditorScreenKeys extends WidgetKeys {
  static const Key content = ValueKey((GroupRuleEditorScreenKeys, #content));
  static const Key outcome = ValueKey((GroupRuleEditorScreenKeys, #outcome));
}
