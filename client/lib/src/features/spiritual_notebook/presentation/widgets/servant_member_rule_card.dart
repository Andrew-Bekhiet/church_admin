import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// «قانونه الروحي» on a member's page: where his rule comes from and how many
/// items are added on top. It opens his rule and level.
class ServantMemberRuleCard extends StatelessWidget {
  /// Where his rule comes from («من قانون فصل رابعة، وبندين زيادة»); none
  /// while his rule is not read.
  final String? summary;
  final VoidCallback onTap;

  const ServantMemberRuleCard({
    required this.onTap,
    this.summary,
    super.key,
  });

  @override
  Widget build(BuildContext context) => Card.outlined(
    color: ColorScheme.of(context).surfaceContainerLowest,
    clipBehavior: Clip.antiAlias,
    child: ListTile(
      key: ServantMemberRuleCardKeys.self,
      leading: const Icon(Symbols.assignment),
      title: Text(Translations.of(context).notebookClass.member.rule),
      subtitle: switch (summary) {
        final summary? => Text(summary, key: ServantMemberRuleCardKeys.summary),
        null => null,
      },
      trailing: const Icon(Symbols.chevron_forward),
      onTap: onTap,
    ),
  );
}

abstract final class ServantMemberRuleCardKeys extends WidgetKeys {
  static const Key self = ValueKey((ServantMemberRuleCardKeys, #self));
  static const Key summary = ValueKey((ServantMemberRuleCardKeys, #summary));
}
