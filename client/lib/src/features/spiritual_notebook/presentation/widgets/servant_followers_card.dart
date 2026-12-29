import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/follower_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/follower_view_in_words.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// Who follows the servant's notebook, what each may do and when he last
/// looked.
class ServantFollowersCard extends StatelessWidget {
  final List<FollowerView> followers;

  final bool showsWhoReadsAnswers;

  const ServantFollowersCard({
    required this.followers,
    required this.showsWhoReadsAnswers,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);

    if (followers.isEmpty) {
      return Card.outlined(
        key: ServantFollowersCardKeys.self,
        color: ColorScheme.of(context).surfaceContainerLowest,
        child: Padding(
          padding: const EdgeInsetsDirectional.all(14),
          child: Text(
            texts.notebookAccount.followers.empty,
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
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${texts.notebookAccount.followers.role(role: follower.role)} · ${follower.permissionsIn(texts)}\n${follower.lastViewedIn(texts)}',
                    key: ServantFollowersCardKeys.followerDetailsFor(i),
                  ),
                  if (showsWhoReadsAnswers && follower.readsSharedAnswers)
                    Text(
                      texts.notebookAccount.followers.readsSharedAnswers,
                      key: ServantFollowersCardKeys.readsAnswersFor(i),
                    ),
                ],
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

  static Key readsAnswersFor(int index) =>
      ValueKey((ServantFollowersCardKeys, #readsAnswersFor, index));
}
