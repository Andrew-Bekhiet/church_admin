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

  const ServantMemberRuleEditor({
    required this.state,
    required this.knownCohorts,
    required this.canAddItems,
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
        Text('دوسة تضيف أو تعدّل الأيام', style: mutedStyle),
        RuleSectionsView(
          entries: state.entries,
          knownCohorts: knownCohorts,
          onTap: isSaving
              ? null
              : (entry) => unawaited(_editItem(context, entry)),
        ),
        if (canAddItems)
          RuleAddItemButton(
            key: ServantMemberRuleScreenKeys.addItem,
            onPressed: isSaving ? null : () => unawaited(_addItem(context)),
          ),
        if (rule.groupEntries case final entries when entries.isNotEmpty)
          RuleLockedItems(
            key: ServantMemberRuleScreenKeys.groupItems,
            title: rule.groupItemsTitle(known: knownCohorts),
            entries: entries,
            namesSources: rule.groupRulesDiffer(known: knownCohorts),
            knownCohorts: knownCohorts,
          ),
      ],
    );
  }

  void _chooseStart(BuildContext context, CairoDay day) =>
      context.read<ServantMemberRuleCubit>().chooseStart(day);

  Future<void> _editItem(BuildContext context, RuleEntry entry) async {
    if (!context.isCurrentRoute) return;
    final cubit = context.read<ServantMemberRuleCubit>();
    final edit = await RuleItemSheet.show(context, entry: entry);
    if (edit != null) cubit.editItem(entry.item, edit);
  }

  Future<void> _addItem(BuildContext context) async {
    if (!context.isCurrentRoute) return;
    final cubit = context.read<ServantMemberRuleCubit>();
    final item = await showModalBottomSheet<NewRuleItem>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) =>
          BlocBuilder<ServantMemberRuleCubit, ServantMemberRuleState>(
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
              );
            },
          ),
    );
    if (item != null) cubit.addItem(item);
  }
}
