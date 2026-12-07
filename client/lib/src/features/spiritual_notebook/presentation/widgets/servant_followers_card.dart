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
        key: ServantAccountScreenKeys.followersSection,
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
      key: ServantAccountScreenKeys.followersSection,
      child: Column(
        children: [
          for (final (i, follower) in followers.indexed) ...[
            if (i > 0) const Divider(height: 1),
            ListTile(
              key: ServantAccountScreenKeys.followerFor(i),
              leading: const Icon(Symbols.visibility),
              isThreeLine: true,
              title: Text(follower.name),
              subtitle: Text(
                '${follower.roleLabel} · ${follower.permissionsLabel}\n${follower.lastViewedLabel}',
                key: ServantAccountScreenKeys.followerDetailsFor(i),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
