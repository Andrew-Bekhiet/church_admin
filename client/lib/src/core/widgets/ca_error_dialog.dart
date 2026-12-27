import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/session_replay_unmask.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:material_ui/material_ui.dart';

class CAErrorDialog extends StatelessWidget {
  // ignore: no-object-declaration
  final Object exception;

  /// Shown instead of [exception].
  final String? message;

  const CAErrorDialog({required this.exception, this.message, super.key});

  @override
  Widget build(BuildContext context) {
    try {
      final theme = Theme.of(context);

      return SessionReplayUnmask(
        child: AlertDialog(
          actions: [
            TextButton(
              key: CAErrorDialogKeys.dismissButton,
              onPressed: Navigator.of(context).pop,
              child: Text(
                t.core.error.dismiss,
                style: TextStyle(
                  color: theme.colorScheme.onErrorContainer,
                ),
              ),
            ),
          ],
          scrollable: true,
          backgroundColor: theme.colorScheme.errorContainer,
          title: Text(
            t.core.error.title,
            style: TextStyle(
              color: theme.colorScheme.onErrorContainer,
            ),
          ),
          content: Directionality(
            textDirection: message == null
                ? TextDirection.ltr
                : Directionality.of(context),
            child: Text(
              message ??
                  switch (exception) {
                    final FlutterErrorDetails e =>
                      '${e.exceptionAsString()}\n$e',
                    _ => exception.toString(),
                  },
              key: CAErrorDialogKeys.message,
              style: TextStyle(
                color: theme.colorScheme.onErrorContainer,
              ),
            ),
          ),
        ),
      );
    } catch (e, stack) {
      return CAErrorDialog(
        exception: FlutterErrorDetails(exception: e, stack: stack),
      );
    }
  }
}

abstract final class CAErrorDialogKeys extends WidgetKeys {
  static const Key message = ValueKey((CAErrorDialogKeys, #message));
  static const Key dismissButton = ValueKey((
    CAErrorDialogKeys,
    #dismissButton,
  ));
}
