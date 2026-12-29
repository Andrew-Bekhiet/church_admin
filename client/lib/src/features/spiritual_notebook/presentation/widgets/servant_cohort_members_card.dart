import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_member_summary.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/resolved_person_info.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_member_tile.dart';
import 'package:material_ui/material_ui.dart';

/// The members a cohort list shows, each opening his page, on the light
/// card: the theme's tan card hides their status lines and tree chips.
class ServantCohortMembersCard extends StatelessWidget {
  final List<CohortMemberSummary> members;
  final ResolvedPersonInfo Function(CohortMemberSummary member) personOf;

  /// How long a member's tree has been thirsty, in words; null while watered.
  final String? Function(CohortMemberSummary member) thirstyForOf;
  final ValueChanged<ResolvedPersonInfo> onMemberTap;

  const ServantCohortMembersCard({
    required this.members,
    required this.personOf,
    required this.thirstyForOf,
    required this.onMemberTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Card.outlined(
      color: ColorScheme.of(context).surfaceContainerLowest,
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (final (index, member) in members.indexed) ...[
            if (index > 0) const Divider(height: 1),
            ServantMemberTile(
              member: member,
              person: personOf(member),
              thirstyFor: thirstyForOf(member),
              onTap: () => onMemberTap(personOf(member)),
            ),
          ],
        ],
      ),
    );
  }
}
