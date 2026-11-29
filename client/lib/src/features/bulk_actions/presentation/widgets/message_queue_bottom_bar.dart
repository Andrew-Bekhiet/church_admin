import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class MessageQueueBottomBar extends StatelessWidget {
  static const Size _buttonMinimumSize = Size(64, 56);

  final MessageRunSending state;
  final Widget channelIcon;
  final Duration nextChatDelay;
  final VoidCallback onOpenChat;
  final VoidCallback onSkip;
  final VoidCallback onConfirmSent;
  final VoidCallback onMarkNotSent;
  final VoidCallback onCancelNextChatCountdown;

  const MessageQueueBottomBar({
    required this.state,
    required this.channelIcon,
    required this.nextChatDelay,
    required this.onOpenChat,
    required this.onSkip,
    required this.onConfirmSent,
    required this.onMarkNotSent,
    required this.onCancelNextChatCountdown,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final primaryStyle = theme.primaryContainerFilledButtonStyle.copyWith(
      minimumSize: const WidgetStatePropertyAll(_buttonMinimumSize),
    );
    final nextRecipient = state.remainingAfterCurrent.firstOrNull;
    final isRetry = state.chatState == CurrentChatState.failedToOpen;

    return DecoratedBox(
      decoration: BoxDecoration(
        border: BorderDirectional(
          top: BorderSide(color: colorScheme.outlineVariant),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsetsDirectional.only(
            start: 16,
            end: 16,
            top: 12,
            bottom: 20,
          ),
          child: switch (state.chatState) {
            CurrentChatState.unopened || CurrentChatState.failedToOpen => Row(
              spacing: 10,
              children: [
                Expanded(
                  child: FilledButton.icon(
                    key: MessageQueueBottomBarKeys.openChatButton,
                    style: primaryStyle,
                    icon: isRetry ? const Icon(Symbols.refresh) : channelIcon,
                    label: Text(isRetry ? 'أعد المحاولة' : 'افتح المحادثة'),
                    onPressed: onOpenChat,
                  ),
                ),
                OutlinedButton(
                  key: MessageQueueBottomBarKeys.skipButton,
                  style: OutlinedButton.styleFrom(
                    minimumSize: _buttonMinimumSize,
                    foregroundColor: colorScheme.onSurface,
                  ),
                  onPressed: onSkip,
                  child: const Text('تخطَّ'),
                ),
              ],
            ),

            CurrentChatState.open => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              spacing: 10,
              children: [
                Text(
                  'هل أرسلتَ الرسالة إلى ${state.current.firstName}؟',
                  key: MessageQueueBottomBarKeys.sentQuestion,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleSmall,
                ),
                if ((state.secondsBeforeNextChat, nextRecipient) case (
                  final seconds?,
                  final next?,
                ))
                  NextChatCountdownStrip(
                    key: MessageQueueBottomBarKeys.countdown,
                    secondsLeft: seconds,
                    nextFirstName: next.firstName,
                    nextChatDelay: nextChatDelay,
                    onCancel: onCancelNextChatCountdown,
                  ),
                Row(
                  spacing: 10,
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        key: MessageQueueBottomBarKeys.confirmSentButton,
                        style: primaryStyle,
                        iconAlignment: IconAlignment.end,
                        icon: const Icon(Symbols.chevron_forward),
                        label: const Text('أُرسلت، التالي'),
                        onPressed: onConfirmSent,
                      ),
                    ),
                    OutlinedButton(
                      key: MessageQueueBottomBarKeys.markNotSentButton,
                      style: OutlinedButton.styleFrom(
                        minimumSize: _buttonMinimumSize,
                        foregroundColor: colorScheme.error,
                        side: BorderSide(color: colorScheme.error, width: 1.5),
                      ),
                      onPressed: onMarkNotSent,
                      child: const Text('لم تُرسل'),
                    ),
                  ],
                ),
              ],
            ),
          },
        ),
      ),
    );
  }
}

abstract final class MessageQueueBottomBarKeys extends WidgetKeys {
  static const Key openChatButton = ValueKey((
    MessageQueueBottomBarKeys,
    #openChatButton,
  ));
  static const Key skipButton = ValueKey((
    MessageQueueBottomBarKeys,
    #skipButton,
  ));
  static const Key sentQuestion = ValueKey((
    MessageQueueBottomBarKeys,
    #sentQuestion,
  ));
  static const Key countdown = ValueKey((
    MessageQueueBottomBarKeys,
    #countdown,
  ));
  static const Key confirmSentButton = ValueKey((
    MessageQueueBottomBarKeys,
    #confirmSentButton,
  ));
  static const Key markNotSentButton = ValueKey((
    MessageQueueBottomBarKeys,
    #markNotSentButton,
  ));
}
