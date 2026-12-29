import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/services/theming_service.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/bulk_actions/application/current_chat_state.dart';
import 'package:church_admin/src/features/bulk_actions/application/message_run_state.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/widgets/queue/next_chat_countdown_strip.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/widgets/shared/message_run_bottom_bar.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class MessageQueueBottomBar extends StatelessWidget {
  static const Size _buttonMinimumSize = Size(64, 56);

  final MessageRunSending state;
  final Widget channelIcon;
  final String openChatLabel;
  final Duration nextChatDelay;
  final VoidCallback onOpenChat;
  final VoidCallback onSkip;
  final VoidCallback onConfirmSent;
  final VoidCallback onMarkNotSent;
  final VoidCallback onCancelNextChatCountdown;

  const MessageQueueBottomBar({
    required this.state,
    required this.channelIcon,
    required this.openChatLabel,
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
    final texts = Translations.of(context).bulkActions;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final primaryStyle = theme.primaryContainerFilledButtonStyle.copyWith(
      minimumSize: const WidgetStatePropertyAll(_buttonMinimumSize),
    );
    final isRetry = state.chatState == CurrentChatState.failedToOpen;
    final nextFirstName = switch (state.chatState) {
      CurrentChatState.unopened ||
      CurrentChatState.failedToOpen => state.current.firstName,
      CurrentChatState.open =>
        state.remainingAfterCurrent.firstOrNull?.firstName,
    };

    return MessageRunBottomBar(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: 10,
        children: [
          if (state.chatState == CurrentChatState.open)
            Text(
              texts.queueBottomBar.sentQuestion(
                firstName: state.current.firstName,
              ),
              key: MessageQueueBottomBarKeys.sentQuestion,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleSmall,
            ),
          if ((state.secondsBeforeNextChat, nextFirstName) case (
            final seconds?,
            final firstName?,
          ))
            NextChatCountdownStrip(
              key: MessageQueueBottomBarKeys.countdown,
              secondsLeft: seconds,
              nextFirstName: firstName,
              nextChatDelay: nextChatDelay,
              onCancel: onCancelNextChatCountdown,
            ),
          Row(
            spacing: 10,
            children: switch (state.chatState) {
              CurrentChatState.unopened || CurrentChatState.failedToOpen => [
                Expanded(
                  child: FilledButton.icon(
                    key: MessageQueueBottomBarKeys.openChatButton,
                    style: primaryStyle,
                    icon: isRetry ? const Icon(Symbols.refresh) : channelIcon,
                    label: Text(
                      isRetry ? texts.queueBottomBar.retry : openChatLabel,
                    ),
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
                  child: Text(texts.queueBottomBar.skip),
                ),
              ],

              CurrentChatState.open => [
                Expanded(
                  child: FilledButton.icon(
                    key: MessageQueueBottomBarKeys.confirmSentButton,
                    style: primaryStyle,
                    iconAlignment: IconAlignment.end,
                    icon: const Icon(Symbols.chevron_forward),
                    label: Text(texts.queueBottomBar.confirmSent),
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
                  child: Text(texts.queueBottomBar.markNotSent),
                ),
              ],
            },
          ),
        ],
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
