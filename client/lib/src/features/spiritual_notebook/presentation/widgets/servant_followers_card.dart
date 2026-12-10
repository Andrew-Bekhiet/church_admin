import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// Who follows the servant's notebook, what each may do and when he last
/// looked.
class ServantFollowersCard extends StatelessWidget {
  final List<FollowerView> followers;

  const ServantFollowersCard({required this.followers, super.key});

  @override
  Widget build(BuildContext context) {
    if (followers.isEmpty) {
      return Card.outlined(
        key: ServantFollowersCardKeys.self,
        color: ColorScheme.of(context).surfaceContainerLowest,
        child: Padding(
          padding: const EdgeInsetsDirectional.all(14),
          child: Text(
            'مفيش حد بيتابع نوتتك حالياً.',
            style: TextTheme.of(context).bodySmall?.copyWith(
              color: ColorScheme.of(context).onSurfaceVariant,
            ),
          ),
        ),
      );
    }

    return Card.outlined(
      key: ServantFollowersCardKeys.self,
      color: ColorScheme.of(context).surfaceContainerLowest,
      child: Column(
        children: [
          for (final (i, follower) in followers.indexed) ...[
            if (i > 0) const Divider(height: 1),
            ListTile(
              key: ServantFollowersCardKeys.followerFor(i),
              leading: const Icon(Symbols.visibility),
              isThreeLine: true,
              title: Text(follower.name),
              subtitle: Text(
                '${follower.roleLabel} · ${follower.permissionsLabel}\n${follower.lastViewedLabel}',
                key: ServantFollowersCardKeys.followerDetailsFor(i),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

abstract final class ServantFollowersCardKeys extends WidgetKeys {
  static const Key self = ValueKey((ServantFollowersCardKeys, #self));

  static Key followerFor(int index) =>
      ValueKey((ServantFollowersCardKeys, #followerFor, index));

  static Key followerDetailsFor(int index) =>
      ValueKey((ServantFollowersCardKeys, #followerDetailsFor, index));
}
