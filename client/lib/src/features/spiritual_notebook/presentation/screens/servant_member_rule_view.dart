import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The loaded rule as «قانوني» draws it: whose it is, where it comes from,
/// who set it, the next one, and its weekdays; or the editor for a servant
/// who may change it. The editor changes his own rule only: what classes'
/// and services' rules add shows apart, each item with where it comes from.
class ServantMemberRuleView extends StatelessWidget {
  final ServantMemberRuleLoaded state;

  /// The member's name, at the head of his rule.
  final String displayName;

  /// The cohorts the app holds: they say whether the cohort a rule comes
  /// from is a class or a service.
  final List<CoreCohort> knownCohorts;

  /// Opens «+ بند» for his own rule; null hides it (group rules off).
  final VoidCallback? onAddItem;

  const ServantMemberRuleView({
    required this.state,
    required this.displayName,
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
        ServantRuleHeader(
          key: ServantMemberRuleScreenKeys.header,
          displayName: displayName,
          rule: rule,
          ownRule: false,
          knownCohorts: knownCohorts,
        ),
        const SizedBox(height: 12),
        if (state.canSetRule && groupItems.isNotEmpty) ...[
          ServantRuleItemsCard(
            key: ServantMemberRuleScreenKeys.groupItems,
            title: 'من قوانين جماعية',
            note: 'بتتغير من قانون الفصل أو الخدمة، مش من هنا.',
            rows: [
              for (final item in groupItems)
                ServantRuleItemRow(
                  item: item,
                  source: item.cohortSourceInWords(known: knownCohorts),
                ),
            ],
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
