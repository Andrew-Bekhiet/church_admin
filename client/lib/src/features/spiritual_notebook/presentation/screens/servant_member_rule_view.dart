import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// The loaded rule: where it comes from, who set it, the next one, and the
/// editor for a servant who may change it. The editor changes his own rule
/// only: what classes' and services' rules add shows apart, each item with
/// where it comes from.
class ServantMemberRuleView extends StatelessWidget {
  final ServantMemberRuleLoaded state;

  /// The cohorts the app holds: they say whether the cohort a rule comes
  /// from is a class or a service.
  final List<CoreCohort> knownCohorts;

  /// Opens «+ بند» for his own rule; null hides it (group rules off).
  final VoidCallback? onAddItem;

  const ServantMemberRuleView({
    required this.state,
    this.knownCohorts = const [],
    this.onAddItem,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = TextTheme.of(context);
    final colorScheme = ColorScheme.of(context);
    final rule = state.rule;
    final groupItems = rule.groupItems;

    return ListView(
      padding: const EdgeInsetsDirectional.only(
        start: 16,
        top: 12,
        end: 16,
        bottom: 24,
      ),
      children: [
        Card.outlined(
          color: colorScheme.surfaceContainerLowest,
          child: ListTile(
            leading: const Icon(Symbols.assignment),
            title: Text(
              rule.fullRuleSource?.origin(known: knownCohorts) ??
                  rule.source.label,
              key: ServantMemberRuleScreenKeys.ruleSource,
            ),
            subtitle: Text(
              [
                if (rule.setByName case final name?) 'حطّه $name',
                if (rule.effectiveDate case final date?)
                  'من يوم: ${date.leftToRightDate}',
              ].join(' · '),
              key: ServantMemberRuleScreenKeys.ruleSince,
            ),
          ),
        ),
        if (rule.upcoming case final upcoming?) ...[
          const SizedBox(height: 8),
          Card.filled(
            key: ServantMemberRuleScreenKeys.upcomingRule,
            color: colorScheme.primaryContainer,
            child: ListTile(
              leading: Icon(
                Symbols.event,
                color: colorScheme.onPrimaryContainer,
              ),
              title: Text(
                'قانون جديد يبدأ من '
                '${upcoming.effectiveDate?.leftToRightDate ?? ''}',
                key: ServantMemberRuleScreenKeys.upcomingRuleStart,
                style: textTheme.bodyLarge?.copyWith(
                  color: colorScheme.onPrimaryContainer,
                ),
              ),
            ),
          ),
        ],
        const SizedBox(height: 16),
        if (state.canSetRule && groupItems.isNotEmpty) ...[
          Card.outlined(
            key: ServantMemberRuleScreenKeys.groupItems,
            color: colorScheme.surfaceContainerLowest,
            child: Padding(
              padding: const EdgeInsetsDirectional.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 10,
                children: [
                  Text('من قوانين جماعية', style: textTheme.titleSmall),
                  Text(
                    'بتتغير من قانون الفصل أو الخدمة، مش من هنا.',
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  for (final item in groupItems)
                    ServantRuleItemRow(
                      item: item,
                      source: item.cohortSourceInWords(known: knownCohorts),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
        if (rule.ownRuleTakesOverInWords(known: knownCohorts)
            case final takesOver? when state.canSetRule) ...[
          Text(
            takesOver,
            key: ServantMemberRuleScreenKeys.ownRuleTakesOver,
            style: textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (state.canSetRule)
          ServantRuleEditor(
            key: ServantMemberRuleScreenKeys.editor,
            rule: rule.ownPart,
            isSaving: state is ServantMemberRuleSaving,
            addedItems: state.addedItems,
            onAddItem: onAddItem,
            onSave: (effectiveDate, weekdays) => unawaited(
              context.read<ServantMemberRuleCubit>().saveRule(
                effectiveDate: effectiveDate,
                weekdays: weekdays,
              ),
            ),
          )
        else
          ServantRuleReadOnlyView(
            key: ServantMemberRuleScreenKeys.readOnlyRule,
            rule: rule,
            knownCohorts: knownCohorts,
          ),
      ],
    );
  }
}
