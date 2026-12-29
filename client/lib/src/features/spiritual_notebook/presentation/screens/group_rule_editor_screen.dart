import 'dart:async';

import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/utils/current_route.dart';
import 'package:church_admin/src/core/widgets/confirmation_dialog.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/bible_books_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/group_rule_editor_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/group_rule_editor_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/rule_questions_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_draft.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_entry.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/standing_questions_changes.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/group_rule_editor_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/rule_suggestions.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/rule_verses_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/bring_into_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/group_rule_draft_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/leaving_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/old_answers_notes.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/rule_save_error_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/add_rule_item_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/group_rule_settings_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/question_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_item_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_save_bar.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/unsaved_changes_guard.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/rule_questions_access.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class GroupRuleEditorScreen extends ConsumerStatefulWidget {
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
  ConsumerState<GroupRuleEditorScreen> createState() =>
      _GroupRuleEditorScreenState();
}

class _GroupRuleEditorScreenState extends ConsumerState<GroupRuleEditorScreen> {
  late final GroupRuleEditorCubit _cubit = GroupRuleEditorCubit(
    cohort: widget.cohort,
    rule: widget.rule,
    offered: widget.offered,
    groupRulesApi: ref.read(coreGroupRulesApiProvider),
  );

  final GlobalKey _problemKey = GlobalKey();
  bool _isOnStandingQuestions = false;

  // None while questions are off, so nothing is asked of the Core.
  RuleQuestionsCubit? _questions;

  late final _suggestions = switch (_questions) {
    final questions? => (ValueChanged<String> onChosen) => RuleSuggestions(
      questions: questions,
      onChosen: onChosen,
    ),
    null => null,
  };

  @override
  void initState() {
    super.initState();
    if (ref
        .read(spiritualNotebookBootstrapCubitProvider)
        .state
        .hasRuleQuestionsWith(ref.read(featureFlagsRepoProvider))) {
      final questions = _questions = RuleQuestionsCubit(
        questionsApi: ref.read(coreQuestionsApiProvider),
      );
      unawaited(questions.load());
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).notebookRules;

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
          words: LeavingWords.ruleEditor(isSaving: state.isSaving),
          child: Scaffold(
            appBar: AppBar(
              title: Text(switch (state.draft) {
                NewGroupRuleDraft() => texts.groupRuleEditor.createTitle,
                EditedGroupRuleDraft() => texts.groupRuleEditor.editTitle,
              }),
            ),
            bottomNavigationBar: RuleSaveBar(
              label: texts.groupRuleEditor.save,
              isSaving: state.isSaving,
              note: state.draft.reachInWords(widget.cohort),
              error: switch (state.saveError) {
                CoreFeatureDisabledException(isAboutVerses: false) =>
                  texts.groupRules.featureOff,
                final error => error?.inRuleSaveWords(
                  addsQuestion: state.draft.week.addsQuestionTo(
                    state.draft.savedWeek,
                  ),
                  where: texts.saveFailed.inCohort(cohort: widget.cohort.name),
                  week: state.draft.week,
                ),
              },
              onSave: () => unawaited(_save()),
            ),
            body: GroupRuleEditorView(
              key: GroupRuleEditorScreenKeys.content,
              state: state,
              problemKey: _problemKey,
              title: texts.groupRules.title(cohortName: widget.cohort.name),
              onEditItem: (entry) => unawaited(_editItem(entry)),
              onOpenSettings: () => unawaited(_openSettings()),
              onAddItem: () => unawaited(_addItem()),
              locksVerses: !ref
                  .read(spiritualNotebookBootstrapCubitProvider)
                  .state
                  .hasRuleVersesWith(ref.read(featureFlagsRepoProvider)),
              onStandingQuestions: _questions == null
                  ? null
                  : () => unawaited(_openStandingQuestions()),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openSettings() async {
    if (!context.isCurrentRoute) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => BlocBuilder<GroupRuleEditorCubit, GroupRuleEditorState>(
        bloc: _cubit,
        builder: (context, state) => GroupRuleSettingsSheet(
          draft: state.draft,
          error: switch (state.datesProblem) {
            final problem? =>
              Translations.of(context).notebookRules.groupRuleEditor.problem(
                problem: problem,
              ),
            null => null,
          },
          onModeChosen: _cubit.chooseMode,
          onAudienceToggled: _cubit.toggleAudience,
          onStartChosen: _cubit.chooseStart,
          onEndChosen: _cubit.chooseEnd,
        ),
      ),
    );
  }

  Future<void> _editItem(RuleEntry entry) async {
    if (!context.isCurrentRoute) return;
    final draft = _cubit.state.draft;
    final edit = await switch (entry.item) {
      RuleItem(question: _?) => QuestionSheet.show(
        context,
        entry: entry,
        oldAnswers: _oldAnswersOf(draft).of(entry.item.key),
        suggestions: _suggestions,
      ),
      RuleItem(verses: _?) => RuleVersesSheet.show(
        context,
        entry: entry,
        saved: draft.savedWeek.itemWith(entry.item.key),
        startsOn: draft.startsOn,
        endsOn: draft.endsOn,
      ),
      _ => RuleItemSheet.show(context, entry: entry),
    };
    if (edit != null) _cubit.editItem(edit);
  }

  Future<void> _openStandingQuestions() async {
    // A pushed route is not seen in the same frame, so a flag holds it.
    if (_isOnStandingQuestions || !context.isCurrentRoute) return;
    _isOnStandingQuestions = true;
    try {
      final draft = _cubit.state.draft;
      final changes = await StandingQuestionsRoute(
        saved: draft.savedWeek,
        week: draft.week,
        oldAnswers: _oldAnswersOf(draft),
      ).pushForResult<StandingQuestionsChanges>(context);
      if (changes != null) _cubit.takeQuestions(changes);
    } finally {
      _isOnStandingQuestions = false;
    }
  }

  Future<void> _addItem() async {
    if (!context.isCurrentRoute) return;
    final bootstrap = ref.read(spiritualNotebookBootstrapCubitProvider);
    final featureFlags = ref.read(featureFlagsRepoProvider);
    final item = await AddRuleItemSheet.pickNewItem(
      context,
      writeQuestion: () =>
          QuestionSheet.showNew(context, suggestions: _suggestions),
      writeVerses: () => RuleVersesSheet.showNew(
        context,
        startsOn: _cubit.state.draft.startsOn,
        endsOn: _cubit.state.draft.endsOn,
      ),
      sheet: (_) => BlocBuilder<GroupRuleEditorCubit, GroupRuleEditorState>(
        bloc: _cubit,
        builder: (_, state) => AddRuleItemSheet(
          programItems: state.draft.programItemsToAdd,
          books: state.bibleBooks.books,
          booksFailed: state.bibleBooks is BibleBooksFailed,
          onLoadBooks: () => unawaited(_cubit.loadBooks()),
          offersQuestions: _questions != null,
          offersVerses: bootstrap.state.hasRuleVersesWith(featureFlags),
        ),
      ),
    );
    if (item != null) _cubit.addItem(item);
  }

  OldAnswersNotes _oldAnswersOf(GroupRuleDraft draft) => OldAnswersNotes(
    weekBeforeChange: draft.weekBeforeChange,
    from: draft.startsOn,
    today: draft.today,
  );

  Future<void> _save() async {
    final texts = Translations.of(context);

    _cubit.showWhatStopsSaving();
    final draft = _cubit.state.draft;
    // The words stand at the top, and he may have scrolled far under them.
    if (draft.problem != null) return _problemKey.bringIntoView();
    if (!_cubit.state.acceptsEdits) return;
    if (!context.isCurrentRoute) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => ConfirmationDialog(
        title: draft.reachInWords(widget.cohort),
        explanation: switch (draft) {
          EditedGroupRuleDraft(becomesFullRule: true) =>
            texts.notebookRules.groupRuleEditor.becomesFullRule,
          _ => null,
        },
        confirmLabel: texts.notebook.actions.save,
        cancelLabel: texts.notebook.actions.back,
      ),
    );
    if (confirmed != true || !mounted) return;

    await _cubit.save();
  }

  @override
  void dispose() {
    unawaited(_cubit.close());
    unawaited(_questions?.close());

    super.dispose();
  }
}

abstract final class GroupRuleEditorScreenKeys extends WidgetKeys {
  static const Key content = ValueKey((GroupRuleEditorScreenKeys, #content));
}
