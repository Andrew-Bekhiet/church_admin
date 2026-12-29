import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_progress_button_label.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class CoreStatusView extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  /// The action is on its way: the button waits for it.
  final bool isActionInProgress;

  const CoreStatusView({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.isActionInProgress = false,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  factory CoreStatusView.retryableError({
    required String title,
    required VoidCallback onRetry,
    String? message,
    Key? key,
  }) => CoreStatusView(
    key: key,
    icon: Symbols.error_outline,
    title: title,
    subtitle: message ?? t.notebook.statusView.tryLater,
    actionLabel: t.notebook.actions.retry,
    onAction: onRetry,
  );

  /// A follow-up page while `spiritual_notebook_supervision` is off.
  factory CoreStatusView.followUpComingSoon({Key? key}) => CoreStatusView(
    key: key,
    icon: Symbols.schedule,
    title: t.notebook.statusView.followUpComingSoonTitle,
    subtitle: t.notebook.statusView.followUpComingSoonHint,
  );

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
                  onPressed: isActionInProgress ? null : onAction,
                  child: ServantProgressButtonLabel.keepingSize(
                    label: label,
                    isInProgress: isActionInProgress,
                    progressKey: CoreStatusViewKeys.actionProgress,
                  ),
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
  static const Key actionProgress = ValueKey(
    (CoreStatusViewKeys, #actionProgress),
  );
}
