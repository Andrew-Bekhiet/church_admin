import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

class ConfirmationDialog extends StatelessWidget {
  static const String defaultCancelLabel = 'إلغاء';

  final String title;
  final String? explanation;
  final String confirmLabel;
  final String cancelLabel;
  final bool isDestructive;

  /// What stands under the explanation, and what confirming gives back in
  /// place of true. A null answer keeps the dialog open.
  final (Widget, Future<Object?> Function())? form;

  const ConfirmationDialog({
    required this.title,
    required this.confirmLabel,
    this.cancelLabel = defaultCancelLabel,
    this.isDestructive = false,
    this.explanation,
    this.form,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);

    return AlertDialog(
      scrollable: true,
      title: Text(title, key: ConfirmationDialogKeys.title),
      content: switch ((explanation, form)) {
        (null, null) => null,
        _ => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 16,
          children: [
            if (explanation case final explanation?)
              Text(explanation, key: ConfirmationDialogKeys.explanation),
            if (form case (final field, _)) field,
          ],
        ),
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
          onPressed: () => unawaited(_confirm(context)),
          child: Text(confirmLabel),
        ),
      ],
    );
  }

  Future<void> _confirm(BuildContext context) async {
    final answer = switch (form) {
      (_, final read) => await read(),
      null => true,
    };
    if (answer != null && context.mounted) context.popIfCurrent(answer);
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
