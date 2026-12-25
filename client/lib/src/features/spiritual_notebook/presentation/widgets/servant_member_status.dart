import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

/// A member's page with no progress to show: why, and, when it is offered,
/// the way to his rule, which needs none.
class ServantMemberStatus extends StatelessWidget {
  final Widget status;
  final VoidCallback? onOpenRule;

  const ServantMemberStatus({
    required this.status,
    this.onOpenRule,
    super.key,
  });

  @override
  Widget build(BuildContext context) => switch (onOpenRule) {
    null => status,
    final openRule => LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox.shrink(),
              status,
              Padding(
                padding: const EdgeInsetsDirectional.all(16),
                child: ServantMemberRuleCard(onTap: openRule),
              ),
            ],
          ),
        ),
      ),
    ),
  };
}
