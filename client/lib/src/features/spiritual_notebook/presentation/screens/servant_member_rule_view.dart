import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

/// A member's rule: read, or edited by a servant who may change it.
class ServantMemberRuleView extends StatelessWidget {
  final ServantMemberRuleLoaded state;

  /// The member's name, at the head of his rule.
  final String displayName;

  /// The cohorts the app holds: they say whether the cohort a rule comes
  /// from is a class or a service.
  final List<CoreCohort> knownCohorts;

  /// Whether items can be added to his rule.
  final bool canAddItems;

  final VoidCallback? onStandingQuestions;

  final bool locksVerses;

  final Key? problemKey;

  const ServantMemberRuleView({
    required this.state,
    required this.displayName,
    this.knownCohorts = const [],
    this.canAddItems = false,
    this.locksVerses = false,
    this.onStandingQuestions,
    this.problemKey,
    super.key,
  });

  @override
  Widget build(BuildContext context) => ListView(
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
        rule: state.rule,
        ownRule: false,
        knownCohorts: knownCohorts,
      ),
      const SizedBox(height: 16),
      if (state.canSetRule)
        ServantMemberRuleEditor(
          key: ServantMemberRuleScreenKeys.editor,
          state: state,
          knownCohorts: knownCohorts,
          canAddItems: canAddItems,
          onStandingQuestions: onStandingQuestions,
          locksVerses: locksVerses,
          problemKey: problemKey,
        )
      else
        ServantRuleReadOnlyView(
          key: ServantMemberRuleScreenKeys.readOnlyRule,
          weekdays: state.rule.weekdays,
          knownCohorts: knownCohorts,
          today: state.today,
        ),
      if (state.rule.ownEntries.isNotEmpty) ...[
        const SizedBox(height: 16),
        RuleLockedItems.own(
          key: ServantMemberRuleScreenKeys.ownItems,
          rule: state.rule,
          knownCohorts: knownCohorts,
          today: state.today,
        ),
      ],
    ],
  );
}
