import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// The loaded rule: who set it, the next one, and the editor for a servant
/// who may change it.
class ServantMemberRuleView extends StatelessWidget {
  final ServantMemberRuleLoaded state;

  const ServantMemberRuleView({required this.state, super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = TextTheme.of(context);
    final colorScheme = ColorScheme.of(context);
    final rule = state.rule;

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
            title: Text(rule.source.label),
            subtitle: Text(
              [
                if (rule.setByName case final name?) 'حدده: $name',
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
        if (state.canSetRule)
          ServantRuleEditor(
            key: ServantMemberRuleScreenKeys.editor,
            rule: rule,
            isSaving: state is ServantMemberRuleSaving,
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
          ),
      ],
    );
  }
}
