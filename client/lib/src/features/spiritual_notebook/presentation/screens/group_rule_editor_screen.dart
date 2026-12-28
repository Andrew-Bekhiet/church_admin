import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class GroupRuleEditorScreen extends StatefulWidget {
  final CoreCohort cohort;

  /// The rule to edit; none for a new rule.
  final GroupRule? rule;

  /// The program items a rule on the cohort may hold, as the Core lists
  /// them with its rules.
  final List<RuleItem> offered;

  /// Called with the rule the Core saved; the route closes the editor with
  /// it.
  final ValueChanged<GroupRule> onSaved;

  const GroupRuleEditorScreen({
    required this.cohort,
    required this.offered,
    required this.onSaved,
    this.rule,
    super.key,
  });

  @override
  State<GroupRuleEditorScreen> createState() => _GroupRuleEditorScreenState();
}

class _GroupRuleEditorScreenState extends State<GroupRuleEditorScreen> {
  late final GroupRuleEditorCubit _cubit = GroupRuleEditorCubit(
    cohort: widget.cohort,
    rule: widget.rule,
    offered: widget.offered,
  );

  bool _isDialogOpen = false;
  final GlobalKey _problemKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _cubit,
      child: BlocConsumer<GroupRuleEditorCubit, GroupRuleEditorState>(
        listener: (_, state) {
          if (state case GroupRuleEditorSaved(:final saved)) {
            widget.onSaved(saved);
          }
        },
        builder: (_, state) => UnsavedChangesGuard(
          hasUnsavedChanges: state.hasUnsavedChanges,
          isSaving: state.isSaving,
          child: Scaffold(
            appBar: AppBar(
              title: Text(switch (state.draft) {
                NewGroupRuleDraft() => 'قانون جديد',
                EditedGroupRuleDraft() => 'تعديل القانون',
              }),
            ),
            bottomNavigationBar: RuleSaveBar(
              label: 'حفظ القانون',
              isSaving: state.isSaving,
              note: state.draft.reachInWords(widget.cohort),
              error: switch (state.saveError) {
                CoreFeatureDisabledException() =>
                  CohortRulesScreen.featureOffMessage,
                final error => error?.userMessage,
              },
              onSave: () => unawaited(_save()),
            ),
            body: GroupRuleEditorView(
              key: GroupRuleEditorScreenKeys.content,
              state: state,
              problemKey: _problemKey,
              title: 'قانون ${widget.cohort.name}',
              onEditItem: (entry) => unawaited(_editItem(entry)),
              onOpenSettings: () => unawaited(_openSettings()),
              onAddItem: () => unawaited(_addItem()),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openSettings() => _openOnce(
    () => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => BlocBuilder<GroupRuleEditorCubit, GroupRuleEditorState>(
        bloc: _cubit,
        builder: (_, state) => GroupRuleSettingsSheet(
          draft: state.draft,
          error: state.datesProblem?.message,
          onModeChosen: _cubit.chooseMode,
          onAudienceToggled: _cubit.toggleAudience,
          onStartChosen: _cubit.chooseStart,
          onEndChosen: _cubit.chooseEnd,
        ),
      ),
    ),
  );

  Future<void> _editItem(RuleEntry entry) async {
    final edit = await _openOnce(
      () => RuleItemSheet.show(context, entry: entry),
    );
    if (edit != null) _cubit.editItem(entry.item, edit);
  }

  Future<void> _addItem() async {
    final item = await _openOnce(
      () => showModalBottomSheet<NewRuleItem>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (_) => BlocBuilder<GroupRuleEditorCubit, GroupRuleEditorState>(
          bloc: _cubit,
          builder: (_, state) => AddRuleItemSheet(
            programItems: state.draft.programItemsToAdd,
            books: state.bibleBooks.books,
            booksFailed: state.bibleBooks is BibleBooksFailed,
            onLoadBooks: () => unawaited(_cubit.loadBooks()),
          ),
        ),
      ),
    );
    if (item != null) _cubit.addItem(item);
  }

  Future<void> _save() async {
    _cubit.checkBeforeSaving();
    final draft = _cubit.state.draft;
    // The words stand at the top, and he may have scrolled far under them.
    if (draft.problem != null) return _problemKey.bringIntoView();
    if (!_cubit.state.acceptsEdits) return;
    final confirmed = await _openOnce(
      () => showDialog<bool>(
        context: context,
        builder: (_) => ConfirmationDialog(
          title: draft.reachInWords(widget.cohort),
          explanation: switch (draft) {
            EditedGroupRuleDraft(becomesFullRule: true) =>
              'ده هيبقى قانونهم كله.',
            _ => null,
          },
          confirmLabel: 'حفظ',
          cancelLabel: 'رجوع',
        ),
      ),
    );
    if (confirmed != true || !mounted) return;

    await _cubit.save();
  }

  Future<T?> _openOnce<T>(Future<T?> Function() open) async {
    if (_isDialogOpen) return null;
    _isDialogOpen = true;
    try {
      return await open();
    } finally {
      _isDialogOpen = false;
    }
  }

  @override
  void dispose() {
    unawaited(_cubit.close());

    super.dispose();
  }
}

abstract final class GroupRuleEditorScreenKeys extends WidgetKeys {
  static const Key content = ValueKey((GroupRuleEditorScreenKeys, #content));
}
