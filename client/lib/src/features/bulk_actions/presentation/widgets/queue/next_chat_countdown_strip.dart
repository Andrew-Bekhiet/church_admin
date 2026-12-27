import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/bulk_actions/utils/bulk_actions_phrases.dart';
import 'package:material_ui/material_ui.dart';

class NextChatCountdownStrip extends StatelessWidget {
  final int secondsLeft;
  final String nextFirstName;
  final Duration nextChatDelay;
  final VoidCallback onCancel;

  const NextChatCountdownStrip({
    required this.secondsLeft,
    required this.nextFirstName,
    required this.nextChatDelay,
    required this.onCancel,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).bulkActions;
    final textTheme = TextTheme.of(context);
    final colorScheme = ColorScheme.of(context);

    return Semantics(
      liveRegion: true,
      child: Material(
        color: colorScheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: colorScheme.primary, width: 2),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            Positioned.fill(
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: nextChatDelay,
                builder: (_, sweep, child) => FractionallySizedBox(
                  alignment: AlignmentDirectional.centerStart,
                  widthFactor: sweep,
                  child: child,
                ),
                child: ColoredBox(color: colorScheme.secondaryContainer),
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.only(
                start: 12,
                end: 6,
                top: 6,
                bottom: 6,
              ),
              child: Row(
                spacing: 10,
                children: [
                  Text(
                    secondsLeft.inArabicDigits,
                    style: textTheme.headlineMedium,
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          texts.countdown.willOpenChat(
                            firstName: nextFirstName,
                          ),
                          style: textTheme.titleSmall,
                        ),
                        Text(
                          'تلقائيًا بعد ${BulkActionsPhrases.secondsInWords(secondsLeft)}',
                          key: NextChatCountdownStripKeys.secondsLeftInWords,
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  OutlinedButton(
                    key: NextChatCountdownStripKeys.cancelButton,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: colorScheme.onSurface,
                      side: BorderSide(color: colorScheme.primary, width: 1.5),
                    ),
                    onPressed: onCancel,
                    child: Text(texts.countdown.cancel),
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

abstract final class NextChatCountdownStripKeys extends WidgetKeys {
  static const Key secondsLeftInWords = ValueKey((
    NextChatCountdownStripKeys,
    #secondsLeftInWords,
  ));
  static const Key cancelButton = ValueKey((
    NextChatCountdownStripKeys,
    #cancelButton,
  ));
}
