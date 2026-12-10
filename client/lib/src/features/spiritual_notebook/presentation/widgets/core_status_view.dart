import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

class CoreStatusView extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  const CoreStatusView({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    final textTheme = TextTheme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 12,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 32,
                color: colorScheme.onPrimaryContainer,
              ),
            ),
            Text(
              title,
              style: textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            Text(
              subtitle,
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            if (actionLabel case final label? when onAction != null)
              Padding(
                padding: const EdgeInsetsDirectional.only(top: 8),
                child: FilledButton(
                  key: CoreStatusViewKeys.action,
                  onPressed: onAction,
                  child: Text(label),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

abstract final class CoreStatusViewKeys extends WidgetKeys {
  static const Key action = ValueKey((CoreStatusViewKeys, #action));
}
