import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_stat_card.dart';
import 'package:material_ui/material_ui.dart';

/// Figures side by side, every card as tall as the tallest, whichever label
/// takes two lines.
class ServantStatCardRow extends StatelessWidget {
  final List<ServantStatCard> cards;

  const ServantStatCardRow({required this.cards, super.key});

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [for (final card in cards) Expanded(child: card)],
    ),
  );
}
