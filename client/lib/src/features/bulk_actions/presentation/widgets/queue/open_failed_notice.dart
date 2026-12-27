import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class OpenFailedNotice extends StatelessWidget {
  final String title;
  final String reason;
  final ({String label, Widget icon, VoidCallback onPressed})? sendInstead;

  const OpenFailedNotice({
    required this.title,
    required this.reason,
    this.sendInstead,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = TextTheme.of(context);
    final colorScheme = ColorScheme.of(context);

    return DecoratedBox(
      key: OpenFailedNoticeKeys.self,
      decoration: ShapeDecoration(
        color: colorScheme.errorContainer,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            Icon(Symbols.error, color: colorScheme.onErrorContainer),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    key: OpenFailedNoticeKeys.title,
                    style: textTheme.titleSmall?.copyWith(
                      color: colorScheme.onErrorContainer,
                    ),
                  ),
                  Text(
                    Translations.of(context).bulkActions.openFailedNotice
                        .reasonWithConsequence(reason: reason),
                    key: OpenFailedNoticeKeys.reason,
                    style: textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onErrorContainer,
                    ),
                  ),
                  if (sendInstead case (
                    :final label,
                    :final icon,
                    :final onPressed,
                  ))
                    Padding(
                      padding: const EdgeInsetsDirectional.only(top: 10),
                      child: FilledButton.icon(
                        key: OpenFailedNoticeKeys.sendInsteadButton,
                        style: FilledButton.styleFrom(
                          backgroundColor: colorScheme.surface,
                          foregroundColor: colorScheme.onErrorContainer,
                        ),
                        icon: icon,
                        label: Text(label),
                        onPressed: onPressed,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

abstract final class OpenFailedNoticeKeys extends WidgetKeys {
  static const Key self = ValueKey((OpenFailedNoticeKeys, #self));
  static const Key title = ValueKey((OpenFailedNoticeKeys, #title));
  static const Key reason = ValueKey((OpenFailedNoticeKeys, #reason));
  static const Key sendInsteadButton = ValueKey((
    OpenFailedNoticeKeys,
    #sendInsteadButton,
  ));
}
