import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// «نوتتي» with the servant's name, and the buttons to his rule and medals.
class ServantNotebookHeader extends StatelessWidget {
  final String displayName;
  final VoidCallback onOpenOwnRule;
  final VoidCallback onOpenMedals;

  const ServantNotebookHeader({
    required this.displayName,
    required this.onOpenOwnRule,
    required this.onOpenMedals,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = TextTheme.of(context);

    return Row(
      spacing: 8,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text(
                'نوتتي',
                style: textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                displayName,
                style: textTheme.bodyMedium?.copyWith(
                  color: ColorScheme.of(context).onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        IconButton.filledTonal(
          key: ServantNotebookScreenKeys.ownRuleButton,
          tooltip: 'قانوني الروحي',
          icon: const Icon(Symbols.assignment),
          onPressed: onOpenOwnRule,
        ),
        IconButton.filledTonal(
          key: ServantNotebookScreenKeys.medalsButton,
          tooltip: 'أوسمتي',
          icon: const Icon(Symbols.workspace_premium),
          onPressed: onOpenMedals,
        ),
      ],
    );
  }
}
