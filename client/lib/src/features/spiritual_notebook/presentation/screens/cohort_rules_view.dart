import 'dart:async';

import 'package:church_admin/church_admin.dart';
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

  final void Function(GroupRule rule, String? inheritedFrom)? onOpen;

  const CohortRulesView({
    required this.cohort,
    required this.state,
    required this.onEnd,
    this.onEdit,
    this.onOpen,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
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
                'مفيش قانون شغال أو جاي دلوقتي.',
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
                  status.label,
                  key: CohortRulesViewKeys.sectionFor(status),
                  style: textTheme.titleSmall,
                ),
              ),
              for (final rule in rules)
                GroupRuleCard(
                  rule: rule,
                  inheritedFrom: _inheritedFrom(rule),
                  onEdit: _editOf(rule),
                  onEnd: _mayChange(rule) && !state.isEnding
                      ? () => onEnd(rule)
                      : null,
                  onOpen: _editOf(rule) == null ? _openOf(rule) : null,
                ),
            ],
          ExpansionTile(
            key: CohortRulesViewKeys.endedFold,
            tilePadding: EdgeInsetsDirectional.zero,
            title: Text(
              [
                GroupRuleStatus.ended.label,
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
                  child: const Text('إعادة المحاولة'),
                )
              else if (ended.isEmpty)
                Padding(
                  padding: const EdgeInsetsDirectional.all(16),
                  child: Text(
                    'مفيش قوانين خلصت.',
                    key: CohortRulesViewKeys.endedEmpty,
                    style: textTheme.bodyMedium,
                  ),
                )
              else
                for (final rule in ended)
                  GroupRuleCard(
                    rule: rule,
                    inheritedFrom: _inheritedFrom(rule),
                    onOpen: _openOf(rule),
                  ),
            ],
          ),
        ],
      ),
    );
  }

  /// The service a rule comes from when it is not the cohort's own. A
  /// servants cohort's rules are its service's own.
  String? _inheritedFrom(GroupRule rule) =>
      !cohort.isServantsCohort && rule.cohortId != cohort.id
      ? rule.cohortName
      : null;

  bool _mayChange(GroupRule rule) =>
      rule.canEdit && _inheritedFrom(rule) == null;

  VoidCallback? _editOf(GroupRule rule) => switch (onEdit) {
    final edit? when _mayChange(rule) => () => edit(rule),
    _ => null,
  };

  VoidCallback? _openOf(GroupRule rule) => switch (onOpen) {
    final open? => () => open(rule, _inheritedFrom(rule)),
    null => null,
  };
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
