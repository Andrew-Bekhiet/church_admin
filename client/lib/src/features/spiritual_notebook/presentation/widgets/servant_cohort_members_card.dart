import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

/// The members a cohort list shows, each opening his page.
class ServantCohortMembersCard extends StatelessWidget {
  final List<CohortMemberSummary> members;
  final ResolvedPersonInfo Function(CohortMemberSummary member) personOf;
  final ValueChanged<ResolvedPersonInfo> onMemberTap;

  const ServantCohortMembersCard({
    required this.members,
    required this.personOf,
    required this.onMemberTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Card.outlined(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (final (index, member) in members.indexed) ...[
            if (index > 0) const Divider(height: 1),
            ServantMemberTile(
              member: member,
              person: personOf(member),
              onTap: () => onMemberTap(personOf(member)),
            ),
          ],
        ],
      ),
    );
  }
}
