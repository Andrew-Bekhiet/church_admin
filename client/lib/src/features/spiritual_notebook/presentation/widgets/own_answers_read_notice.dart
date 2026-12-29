import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_progress_button_label.dart';
import 'package:material_ui/material_ui.dart';

class OwnAnswersReadNotice extends StatelessWidget {
  final String title;
  final String? message;
  final VoidCallback? onRetry;

  /// The Core is being read again.
  final bool isRetrying;

  const OwnAnswersReadNotice({
    required this.title,
    required this.onRetry,
    this.isRetrying = false,
    this.message,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = TextTheme.of(context);
    final colorScheme = ColorScheme.of(context);

    return Card.outlined(
      margin: EdgeInsets.zero,
      color: colorScheme.surfaceContainerLowest,
      child: Padding(
        padding: const EdgeInsetsDirectional.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            Text(title, style: textTheme.titleSmall),
            if (message case final message?)
              Text(message, style: textTheme.bodySmall),
            FilledButton(
              key: OwnAnswersReadNoticeKeys.retry,
              onPressed: onRetry,
              child: ServantProgressButtonLabel.keepingSize(
                label: Translations.of(context).notebook.actions.tryAgain,
                isInProgress: isRetrying,
                progressKey: OwnAnswersReadNoticeKeys.retryProgress,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

abstract final class OwnAnswersReadNoticeKeys extends WidgetKeys {
  static const Key self = ValueKey((OwnAnswersReadNoticeKeys, #self));
  static const Key retry = ValueKey((OwnAnswersReadNoticeKeys, #retry));
  static const Key retryProgress = ValueKey(
    (OwnAnswersReadNoticeKeys, #retryProgress),
  );
}
