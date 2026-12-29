import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/announced_error_text.dart';
import 'package:material_ui/material_ui.dart';

class RetryableErrorText extends StatelessWidget {
  final String message;
  final Key textKey;
  final Key retryKey;

  final VoidCallback? onRetry;

  const RetryableErrorText({
    required this.message,
    required this.textKey,
    required this.retryKey,
    required this.onRetry,
    super.key,
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      AnnouncedErrorText(message, textKey: textKey),
      if (onRetry case final onRetry?)
        TextButton(
          key: retryKey,
          style: TextButton.styleFrom(
            foregroundColor: ColorScheme.of(context).onSurface,
          ),
          onPressed: onRetry,
          child: Text(Translations.of(context).notebook.actions.tryAgain),
        ),
    ],
  );
}
