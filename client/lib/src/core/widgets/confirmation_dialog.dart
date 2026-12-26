import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

class ConfirmationDialog extends StatelessWidget {
  static const String defaultCancelLabel = 'إلغاء';

  final String title;
  final String? explanation;
  final String confirmLabel;
  final String cancelLabel;
  final bool isDestructive;

  const ConfirmationDialog({
    required this.title,
    required this.confirmLabel,
    this.cancelLabel = defaultCancelLabel,
    this.isDestructive = false,
    this.explanation,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);

    return AlertDialog(
      scrollable: true,
      title: Text(title, key: ConfirmationDialogKeys.title),
      content: switch (explanation) {
        final explanation? => Text(
          explanation,
          key: ConfirmationDialogKeys.explanation,
        ),
        null => null,
      },
      actions: [
        TextButton(
          key: ConfirmationDialogKeys.cancelButton,
          onPressed: () => context.popIfCurrent(false),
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
          onPressed: () => context.popIfCurrent(true),
          child: Text(confirmLabel),
        ),
      ],
    );
  }
}

abstract final class ConfirmationDialogKeys extends WidgetKeys {
  static const Key title = ValueKey((ConfirmationDialogKeys, #title));
  static const Key explanation = ValueKey(
    (ConfirmationDialogKeys, #explanation),
  );
  static const Key cancelButton = ValueKey(
    (ConfirmationDialogKeys, #cancelButton),
  );
  static const Key confirmButton = ValueKey(
    (ConfirmationDialogKeys, #confirmButton),
  );
}
