import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// «نوتتي», with «بيتا» while the notebook is new, and the buttons to the
/// servant's rule, medals and account. A button without its callback is
/// disabled.
class ServantNotebookAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  final bool isBeta;
  final VoidCallback? onOpenOwnRule;
  final VoidCallback? onOpenMedals;
  final VoidCallback? onOpenAccount;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  const ServantNotebookAppBar({
    required this.isBeta,
    this.onOpenOwnRule,
    this.onOpenMedals,
    this.onOpenAccount,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          const Text('نوتتي', key: ServantNotebookAppBarKeys.title),
          if (isBeta)
            const SpiritualNotebookTag.beta(
              key: ServantNotebookAppBarKeys.betaTag,
            ),
        ],
      ),
      actions: [
        IconButton(
          key: ServantNotebookAppBarKeys.ownRuleButton,
          tooltip: 'قانوني الروحي',
          icon: const Icon(Symbols.assignment),
          onPressed: onOpenOwnRule,
        ),
        IconButton(
          key: ServantNotebookAppBarKeys.medalsButton,
          tooltip: 'أوسمتي',
          icon: const Icon(Symbols.workspace_premium),
          onPressed: onOpenMedals,
        ),
        IconButton(
          key: ServantNotebookAppBarKeys.accountButton,
          tooltip: 'حسابي',
          icon: const Icon(Symbols.account_circle),
          onPressed: onOpenAccount,
        ),
      ],
    );
  }
}

abstract final class ServantNotebookAppBarKeys extends WidgetKeys {
  static const Key title = ValueKey((ServantNotebookAppBarKeys, #title));
  static const Key betaTag = ValueKey((ServantNotebookAppBarKeys, #betaTag));
  static const Key ownRuleButton = ValueKey(
    (ServantNotebookAppBarKeys, #ownRuleButton),
  );
  static const Key medalsButton = ValueKey(
    (ServantNotebookAppBarKeys, #medalsButton),
  );
  static const Key accountButton = ValueKey(
    (ServantNotebookAppBarKeys, #accountButton),
  );
}
