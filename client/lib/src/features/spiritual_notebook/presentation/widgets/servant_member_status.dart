import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

/// A member's page with no progress to show: why, and, when it is offered,
/// the way to his rule, which needs none.
class ServantMemberStatus extends StatelessWidget {
  final Widget status;

  /// [status] takes the height left above the card instead of scrolling with
  /// it.
  final bool fillsHeight;
  final VoidCallback? onOpenRule;

  const ServantMemberStatus({
    required this.status,
    this.fillsHeight = false,
    this.onOpenRule,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final openRule = onOpenRule;
    if (openRule == null) return status;
    final ruleCard = Padding(
      padding: const EdgeInsetsDirectional.all(16),
      child: ServantMemberRuleCard(onTap: openRule),
    );
    if (fillsHeight) {
      return Column(
        children: [
          Expanded(child: status),
          ruleCard,
        ],
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [const SizedBox.shrink(), status, ruleCard],
          ),
        ),
      ),
    );
  }
}
