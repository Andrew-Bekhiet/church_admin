import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/image_object_widget.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:material_ui/material_ui.dart';

class AdminUsersRemainingAdmins extends StatelessWidget {
  final User lastVisibleUser;
  final int remainingCount;
  const AdminUsersRemainingAdmins({
    required this.lastVisibleUser,
    required this.remainingCount,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: ClipOval(
        child: Stack(
          fit: StackFit.expand,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Theme.of(context).brightness == Brightness.light
                    ? Colors.black38
                    : Colors.black54,
              ),
              child: Opacity(
                opacity: 0.55,
                child: ImageObjectWidget(lastVisibleUser),
              ),
            ),
            Center(
              child: Text(
                '+$remainingCount',
                key: AdminUsersRemainingAdminsKeys.count,
                style: Theme.of(context).primaryTextTheme.titleMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

abstract final class AdminUsersRemainingAdminsKeys extends WidgetKeys {
  static const Key count = ValueKey((AdminUsersRemainingAdminsKeys, #count));
}
