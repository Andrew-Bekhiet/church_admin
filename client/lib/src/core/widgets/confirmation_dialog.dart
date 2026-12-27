import 'package:material_ui/material_ui.dart';

class ConfirmationDialog extends StatelessWidget {
  static const String defaultCancelLabel = 'إلغاء';
  static const double _contentSpacing = 8;

  final String title;
  final String? explanation;
  final Widget? warning;
  final String confirmLabel;
  final String cancelLabel;
  final bool isDestructive;

  const ConfirmationDialog({
    required this.title,
    required this.confirmLabel,
    this.cancelLabel = defaultCancelLabel,
    this.isDestructive = false,
    this.explanation,
    this.warning,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);

    return AlertDialog(
      title: Text(title),
      content: switch ((explanation, warning)) {
        (null, null) => null,
        (final explanation?, null) => Text(explanation),
        (final explanation, final warning) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: _contentSpacing,
          children: [
            if (explanation != null) Text(explanation),
            ?warning,
          ],
        ),
      },
      actions: [
        TextButton(
          key: ConfirmationDialogKeys.cancelButton,
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(cancelLabel),
        ),
        FilledButton(
          key: ConfirmationDialogKeys.confirmButton,
          style: isDestructive
              ? FilledButton.styleFrom(
                  backgroundColor: colorScheme.error,
                  foregroundColor: colorScheme.onError,
                )
              : null,
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(confirmLabel),
        ),
      ],
    );
  }
}

abstract final class ConfirmationDialogKeys {
  static const Key cancelButton = ValueKey('Confirmation Dialog Cancel Key');
  static const Key confirmButton = ValueKey('Confirmation Dialog Confirm Key');
}
