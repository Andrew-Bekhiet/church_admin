import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

/// A card of a rule's items under a title, as «قانوني» draws a weekday.
///
/// The theme paints a card in `primaryContainer`, the same tan as `primary`,
/// so the card's lines take its on-colour.
class ServantRuleItemsCard extends StatelessWidget {
  final String title;

  /// A line under the title; none when the title says it all.
  final String? note;

  final List<ServantRuleItemRow> rows;

  const ServantRuleItemsCard({
    required this.title,
    required this.rows,
    this.note,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = TextTheme.of(context);
    final onCard = ColorScheme.of(context).onPrimaryContainer;

    return Card.outlined(
      child: Padding(
        padding: const EdgeInsetsDirectional.only(
          start: 14,
          top: 12,
          end: 14,
          bottom: 8,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 6,
          children: [
            Text(title, style: textTheme.titleSmall?.copyWith(color: onCard)),
            if (note case final note?)
              Text(
                note,
                style: textTheme.bodySmall?.copyWith(color: onCard),
              ),
            ...rows,
          ],
        ),
      ),
    );
  }
}
