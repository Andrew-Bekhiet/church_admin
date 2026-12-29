import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// His own rule, to change; what classes' and services' rules put there shows
/// locked under it.
class ServantMemberRuleEditor extends StatelessWidget {
  final ServantMemberRuleLoaded state;
  final List<CoreCohort> knownCohorts;
  final bool canAddItems;

  final VoidCallback? onStandingQuestions;

  final bool locksVerses;

  final Key? problemKey;

  bool get asksQuestions => onStandingQuestions != null;

  const ServantMemberRuleEditor({
    required this.state,
    required this.knownCohorts,
    required this.canAddItems,
    this.locksVerses = false,
    this.onStandingQuestions,
    this.problemKey,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final rule = state.ruleOnFirstDay;
    final isSaving = state is ServantMemberRuleWriting;
    final mutedStyle = TextTheme.of(context).bodyMedium?.copyWith(
      color: ColorScheme.of(context).onSurfaceVariant,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        if (rule.ownRuleTakesOverInWords(known: knownCohorts)
            case final takesOver?)
          Text(
            takesOver,
            key: ServantMemberRuleScreenKeys.ownRuleTakesOver,
            style: mutedStyle,
          ),
        const RuleSectionTitle(title: 'التعديل يبدأ من'),
        RuleStartChips(
          today: state.today,
          startsOn: state.firstDay,
          latest: state.latestStart,
          onChosen: isSaving ? null : (day) => _chooseStart(context, day),
        ),
        if (state.comingRuleSince case final since?)
          Semantics(
            liveRegion: true,
            child: Text(
              'التعديل ده على القانون اللي بيبدأ من ${since.dayAndMonth}',
              key: ServantMemberRuleScreenKeys.comingRule,
              style: mutedStyle,
            ),
          ),
        if (state case ServantMemberRuleSaveBlocked(:final versesOutsideDates?))
          AnnouncedErrorText(
            versesOutsideDates.inWordsFrom(state.today, isNewRule: false),
            key: problemKey,
            textKey: ServantMemberRuleScreenKeys.versesOutsideDates,
          ),
        Text('دوسة تضيف أو تعدّل الأيام', style: mutedStyle),
        RuleSectionsView(
          entries: state.entries,
          today: state.today,
          knownCohorts: knownCohorts,
          locksQuestions: !asksQuestions,
          locksVerses: locksVerses,
          onStandingQuestions: onStandingQuestions,
          onTap: isSaving
              ? null
              : (entry) => unawaited(_editItem(context, entry)),
        ),
        if (canAddItems)
          RuleAddItemButton(
            key: ServantMemberRuleScreenKeys.addItem,
            offersQuestions: asksQuestions,
            onPressed: isSaving ? null : () => unawaited(_addItem(context)),
          ),
        if (rule.groupEntries.isNotEmpty)
          RuleLockedItems(
            key: ServantMemberRuleScreenKeys.groupItems,
            rule: rule,
            knownCohorts: knownCohorts,
            today: state.today,
          ),
      ],
    );
  }

  void _chooseStart(BuildContext context, CairoDay day) =>
      context.read<ServantMemberRuleCubit>().chooseStart(day);

  Future<void> _editItem(BuildContext context, RuleEntry entry) async {
    if (!context.isCurrentRoute) return;
    final cubit = context.read<ServantMemberRuleCubit>();
    final edit = await switch (entry.item) {
      RuleItem(question: _?) => _editQuestion(context, entry),
      RuleItem(verses: _?) => RuleVersesSheet.show(
        context,
        entry: entry,
        saved: state.savedWeek.itemWith(entry.item.key),
        startsOn: state.firstDay,
      ),
      _ => RuleItemSheet.show(context, entry: entry),
    };
    if (edit != null) cubit.editItem(edit);
  }

  Future<RuleItemEdit?> _editQuestion(BuildContext context, RuleEntry entry) {
    final questions = context.read<RuleQuestionsCubit>();

    return QuestionSheet.show(
      context,
      entry: entry,
      oldAnswers: OldAnswersNotes(
        weekBeforeChange: state.weekBeforeChange,
        from: state.firstDay,
        today: state.today,
      ).of(entry.item.key),
      suggestions: (onChosen) =>
          RuleSuggestions(questions: questions, onChosen: onChosen),
    );
  }

  Future<void> _addItem(BuildContext context) async {
    if (!context.isCurrentRoute) return;
    final cubit = context.read<ServantMemberRuleCubit>();
    final item = await AddRuleItemSheet.pickNewItem(
      context,
      writeQuestion: () {
        final questions = context.read<RuleQuestionsCubit>();

        return QuestionSheet.showNew(
          context,
          suggestions: (onChosen) =>
              RuleSuggestions(questions: questions, onChosen: onChosen),
        );
      },
      writeVerses: () =>
          RuleVersesSheet.showNew(context, startsOn: state.firstDay),
      sheet: (_) => BlocBuilder<ServantMemberRuleCubit, ServantMemberRuleState>(
        bloc: cubit,
        builder: (context, state) {
          final loaded = switch (state) {
            final ServantMemberRuleLoaded loaded => loaded,
            _ => null,
          };

          return AddRuleItemSheet(
            programItems: loaded?.programItemsToAdd ?? const [],
            books: loaded?.bibleBooks.books,
            booksFailed: loaded?.bibleBooks is BibleBooksFailed,
            onLoadBooks: () => unawaited(cubit.loadBooks()),
            offersQuestions: asksQuestions,
            offersVerses: !locksVerses,
          );
        },
      ),
    );
    if (item != null) cubit.addItem(item);
  }
}
