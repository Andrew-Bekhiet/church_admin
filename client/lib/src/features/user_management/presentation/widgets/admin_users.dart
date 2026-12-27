import 'dart:math';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/image_object_widget.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/viewable_object_widget.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin/src/features/user_management/presentation/widgets/admin_users_remaining_admins.dart';
import 'package:material_ui/material_ui.dart';

class AdminUsers extends StatelessWidget {
  final List<User> users;

  Future<void> _openAll(BuildContext context) async {
    AnalyticsService.I.track(AdminUsersOpen(users.length));
    await Navigator.of(context).push(
      PageRouteBuilder<void>(
        opaque: false,
        barrierDismissible: true,
        barrierColor: Colors.black45,
        allowSnapshotting: false,
        pageBuilder: (context, animation, secondaryAnimation) => Dialog(
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          clipBehavior: Clip.antiAlias,
          child: const ZoomPageTransitionsBuilder().buildTransitions(
            MaterialPageRoute<void>(
              builder: (_) => const SizedBox.shrink(),
              allowSnapshotting: false,
            ),
            context,
            animation,
            secondaryAnimation,
            DecoratedBox(
              decoration: BoxDecoration(
                color: DialogTheme.of(context).backgroundColor,
              ),
              child: ListView.builder(
                shrinkWrap: true,
                padding: const EdgeInsets.all(8),
                itemCount: users.length,
                itemBuilder: (_, i) => ViewableObjectWidget(
                  users[i],
                  wrapInCard: false,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  const AdminUsers({
    required this.users,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: const BorderRadius.all(Radius.circular(16)),
      onTap: () => _openAll(context),
      child: GridView.builder(
        padding: const EdgeInsets.symmetric(vertical: 8),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 7,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
        ),
        shrinkWrap: true,
        itemCount: min(users.length, 7),
        physics: const NeverScrollableScrollPhysics(),
        itemBuilder: (_, i) {
          final user = users[i];

          if (users.length > 6 && i == 6) {
            return AdminUsersRemainingAdmins(
              lastVisibleUser: user,
              remainingCount: users.length - 6,
            );
          }

          return IgnorePointer(
            child: ImageObjectWidget(user),
          );
        },
      ),
    );
  }
}
