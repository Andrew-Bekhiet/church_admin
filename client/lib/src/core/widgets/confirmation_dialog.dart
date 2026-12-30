import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/current_route.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:material_ui/material_ui.dart';

class ConfirmationDialog extends StatelessWidget {
  final String title;
  final String? explanation;
  final Widget? warning;
  final String confirmLabel;
  final String? cancelLabel;
  final bool isDestructive;

  /// Stands under the explanation.
  final Widget? field;

  /// Closes the dialog with its own answer; null answers true.
  final VoidCallback? onConfirm;

  const ConfirmationDialog({
    required this.title,
    required this.confirmLabel,
    this.isDestructive = false,
    this.explanation,
    this.cancelLabel,
    this.field,
    this.onConfirm,
    this.warning,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);

    return AlertDialog(
      scrollable: true,
      title: Text(title, key: ConfirmationDialogKeys.title),
      content: switch ((explanation, field, warning)) {
        (null, null, null) => null,
        _ => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 16,
          children: [
            if (explanation case final explanation?)
              Text(explanation, key: ConfirmationDialogKeys.explanation),
            ?field,
            ?warning,
          ],
        ),
      },
      actions: [
        TextButton(
          key: ConfirmationDialogKeys.cancelButton,
          onPressed: () => context.popIfCurrent(),
          child: Text(
            cancelLabel ??
                Translations.of(context).core.confirmationDialog.cancel,
          ),
        ),
        FilledButton(
          key: ConfirmationDialogKeys.confirmButton,
          style: isDestructive
              ? FilledButton.styleFrom(
                  backgroundColor: colorScheme.error,
                  foregroundColor: colorScheme.onError,
                )
              : null,
          onPressed: onConfirm ?? () => context.popIfCurrent(true),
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
