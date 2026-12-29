import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin/src/features/user_management/presentation/widgets/manage_user_list_item.dart';
import 'package:church_admin/src/features/user_management/presentation/widgets/manage_users_list_footer.dart';
import 'package:material_ui/material_ui.dart';

class ManageUsersFlatList extends StatelessWidget {
  final List<User> users;
  final bool isLoading;

  const ManageUsersFlatList({
    required this.users,
    required this.isLoading,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(2),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      itemCount: users.length + 1,
      itemBuilder: (_, index) {
        if (index == users.length) {
          return ManageUsersListFooter(isLoading: isLoading);
        }

        final user = users[index];

        return ManageUserListItem(user, key: ValueKey(user.id));
      },
    );
  }
}
