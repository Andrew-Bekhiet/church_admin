import 'dart:async';

import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/cohort_rules_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/cohort_rules_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_status.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/group_rule_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/group_rule_card.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The rules of «قانون <الفصل>»: «شغال دلوقتي», «جاي», and «خلص» folded,
/// which reads the ended rules when it opens. A rule of the service above
/// the cohort is read-only; an ended rule has no menu.
class CohortRulesView extends StatelessWidget {
  final CoreCohort cohort;
  final CohortRulesLoaded state;

  /// Opens the editor on a rule; none while there is no editor.
  final ValueChanged<GroupRule>? onEdit;
  final ValueChanged<GroupRule> onEnd;

  final ValueChanged<GroupRule>? onOpen;

  /// The rules being ended, by id.
  final Set<String> endingRuleIds;

  const CohortRulesView({
    required this.cohort,
    required this.state,
    required this.onEnd,
    this.endingRuleIds = const {},
    this.onEdit,
    this.onOpen,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);
    final cubit = context.read<CohortRulesCubit>();
    final textTheme = TextTheme.of(context);
    final ended = state.rulesWith(GroupRuleStatus.ended);
    final hasCurrent = state.rules.any(
      (rule) => rule.statusOn(state.today) != GroupRuleStatus.ended,
    );

    return RefreshIndicator(
      onRefresh: cubit.load,
      child: ListView(
        padding: const EdgeInsetsDirectional.only(
          start: 16,
          top: 8,
          end: 16,
          bottom: 96,
        ),
        children: [
          if (!hasCurrent)
            Padding(
              padding: const EdgeInsetsDirectional.symmetric(vertical: 24),
              child: Text(
                texts.notebookRules.groupRules.empty,
                key: CohortRulesViewKeys.empty,
                style: textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
            ),
          for (final status in const [
            GroupRuleStatus.active,
            GroupRuleStatus.upcoming,
          ])
            if (state.rulesWith(status) case final rules
                when rules.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsetsDirectional.only(top: 12, bottom: 4),
                child: Text(
                  texts.notebookRules.groupRules.status(status: status),
                  key: CohortRulesViewKeys.sectionFor(status),
                  style: textTheme.titleSmall,
                ),
              ),
              for (final rule in rules)
                GroupRuleCard(
                  rule: rule,
                  inheritedInWords: rule.inheritedIn(texts, cohort),
                  onEdit: switch (onEdit) {
                    final edit? when _mayChange(rule) => () => edit(rule),
                    _ => null,
                  },
                  onEnd: _mayChange(rule) && !state.isEnding
                      ? () => onEnd(rule)
                      : null,
                  onOpen: switch (onOpen) {
                    final open? when onEdit == null || !_mayChange(rule) =>
                      () => open(rule),
                    _ => null,
                  },
                  isEnding: endingRuleIds.contains(rule.id),
                ),
            ],
          ExpansionTile(
            key: CohortRulesViewKeys.endedFold,
            tilePadding: EdgeInsetsDirectional.zero,
            title: Text(
              [
                texts.notebookRules.groupRules.status(
                  status: GroupRuleStatus.ended,
                ),
                if (state.hasEnded) '(${ended.length.inArabicDigits})',
              ].join(' '),
              key: CohortRulesViewKeys.endedTitle,
            ),
            onExpansionChanged: (isOpen) {
              if (isOpen) unawaited(cubit.loadEnded());
            },
            children: [
              if (state.isLoadingEnded)
                const Padding(
                  padding: EdgeInsetsDirectional.all(16),
                  child: CircularProgressIndicator(
                    key: CohortRulesViewKeys.endedLoading,
                  ),
                )
              else if (!state.hasEnded)
                TextButton(
                  key: CohortRulesViewKeys.endedRetry,
                  onPressed: () => unawaited(cubit.loadEnded()),
                  child: Text(texts.notebook.actions.retry),
                )
              else if (ended.isEmpty)
                Padding(
                  padding: const EdgeInsetsDirectional.all(16),
                  child: Text(
                    texts.notebookRules.groupRules.endedEmpty,
                    key: CohortRulesViewKeys.endedEmpty,
                    style: textTheme.bodyMedium,
                  ),
                )
              else
                for (final rule in ended)
                  GroupRuleCard(
                    rule: rule,
                    inheritedInWords: rule.inheritedIn(texts, cohort),
                    onOpen: switch (onOpen) {
                      final open? => () => open(rule),
                      null => null,
                    },
                  ),
            ],
          ),
        ],
      ),
    );
  }

  bool _mayChange(GroupRule rule) =>
      rule.canEdit && rule.inheritedIn(t, cohort) == null;
}

abstract final class CohortRulesViewKeys extends WidgetKeys {
  static const Key empty = ValueKey((CohortRulesViewKeys, #empty));
  static const Key endedTitle = ValueKey((CohortRulesViewKeys, #endedTitle));
  static const Key endedFold = ValueKey((CohortRulesViewKeys, #endedFold));
  static const Key endedLoading = ValueKey(
    (CohortRulesViewKeys, #endedLoading),
  );
  static const Key endedRetry = ValueKey((CohortRulesViewKeys, #endedRetry));
  static const Key endedEmpty = ValueKey((CohortRulesViewKeys, #endedEmpty));

  static Key sectionFor(GroupRuleStatus status) =>
      ValueKey((CohortRulesViewKeys, #sectionFor, status));
}
