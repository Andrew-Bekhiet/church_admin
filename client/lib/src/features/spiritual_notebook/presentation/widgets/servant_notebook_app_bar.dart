import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/spiritual_notebook_tag.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class ServantNotebookAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  static const double _oneLineWidth = 400;

  final bool isBeta;
  final VoidCallback? onOpenOwnRule;
  final VoidCallback? onOpenOwnAnswers;
  final VoidCallback? onOpenMedals;
  final VoidCallback? onOpenAccount;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  const ServantNotebookAppBar({
    required this.isBeta,
    this.onOpenOwnRule,
    this.onOpenOwnAnswers,
    this.onOpenMedals,
    this.onOpenAccount,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).notebookDay;
    // Four buttons leave a narrow phone too little room for one line.
    final isTight =
        onOpenOwnAnswers != null &&
        MediaQuery.sizeOf(context).width < _oneLineWidth;
    final title = [
      Text(texts.title, key: ServantNotebookAppBarKeys.title),
      if (isBeta)
        const SpiritualNotebookTag.beta(key: ServantNotebookAppBarKeys.betaTag),
    ];

    return AppBar(
      titleSpacing: isTight ? 4 : null,
      title: isTight
          // The bar bounds no height of its title, so the two lines would
          // be cut instead of scaled.
          ? ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: kToolbarHeight),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(mainAxisSize: MainAxisSize.min, children: title),
              ),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: title,
            ),
      actions: [
        IconButton(
          key: ServantNotebookAppBarKeys.ownRuleButton,
          tooltip: texts.appBar.ownRule,
          icon: const Icon(Symbols.assignment),
          onPressed: onOpenOwnRule,
        ),
        if (onOpenOwnAnswers case final open?)
          IconButton(
            key: ServantNotebookAppBarKeys.ownAnswersButton,
            tooltip: texts.appBar.answers,
            icon: const Icon(Symbols.edit_note),
            onPressed: open,
          ),
        IconButton(
          key: ServantNotebookAppBarKeys.medalsButton,
          tooltip: texts.appBar.medals,
          icon: const Icon(Symbols.workspace_premium),
          onPressed: onOpenMedals,
        ),
        IconButton(
          key: ServantNotebookAppBarKeys.accountButton,
          tooltip: texts.appBar.account,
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
  static const Key ownAnswersButton = ValueKey(
    (ServantNotebookAppBarKeys, #ownAnswersButton),
  );
  static const Key medalsButton = ValueKey(
    (ServantNotebookAppBarKeys, #medalsButton),
  );
  static const Key accountButton = ValueKey(
    (ServantNotebookAppBarKeys, #accountButton),
  );
}
