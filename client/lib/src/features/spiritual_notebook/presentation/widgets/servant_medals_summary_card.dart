import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

/// How many medals are earned out of all of them, with a bar.
class ServantMedalsSummaryCard extends StatelessWidget {
  final int earnedCount;
  final int totalCount;

  const ServantMedalsSummaryCard({
    required this.earnedCount,
    required this.totalCount,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: '$earnedCount من $totalCount وسام مكتسب',
      child: Card.outlined(
        child: Padding(
          padding: const EdgeInsetsDirectional.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              Text(
                '$earnedCount من $totalCount وسام',
                style: TextTheme.of(
                  context,
                ).titleLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              LinearProgressIndicator(
                value: totalCount > 0 ? earnedCount / totalCount : 0.0,
                minHeight: 8,
                borderRadius: BorderRadius.circular(8),
                color: SpiritualNotebookColors.of(context).warning,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
