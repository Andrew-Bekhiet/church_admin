import 'package:church_admin/src/features/user_management/domain/user_admin_group.dart';
import 'package:church_admin/src/features/user_management/presentation/widgets/manage_user_list_item.dart';
import 'package:church_admin/src/features/user_management/presentation/widgets/manage_users_group_header.dart';
import 'package:church_admin/src/features/user_management/presentation/widgets/manage_users_subgroup_header.dart';
import 'package:material_ui/material_ui.dart';

class ManageUsersGroupSection extends StatelessWidget {
  final UserAdminGroup group;
  final bool expanded;
  final VoidCallback onToggle;

  const ManageUsersGroupSection({
    required this.group,
    required this.expanded,
    required this.onToggle,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return SliverMainAxisGroup(
      slivers: [
        PinnedHeaderSliver(
          child: ManageUsersGroupHeader(
            group: group,
            expanded: expanded,
            onTap: onToggle,
          ),
        ),
        if (expanded)
          for (final subgroup in group.subgroups) ...[
            if (subgroup.title case final title?)
              SliverToBoxAdapter(
                child: ManageUsersSubgroupHeader(
                  title: title,
                  userCount: subgroup.users.length,
                ),
              ),
            SliverList.builder(
              itemCount: subgroup.users.length,
              itemBuilder: (_, index) =>
                  ManageUserListItem(subgroup.users[index]),
            ),
          ],
      ],
    );
  }
}
