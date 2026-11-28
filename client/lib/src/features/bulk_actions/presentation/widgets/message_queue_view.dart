import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class MessageQueueView extends StatelessWidget {
  static const int _upNextNamesShown = 2;
  static const int _largestCountTakingPlural = 10;

  final String title;
  final Widget channelIcon;
  final MessageRunSending state;
  final VoidCallback onStop;
  final ValueChanged<bool> onOpensNextChatOnReturnChanged;
  final ValueChanged<PhoneContact> onSelectPhone;
  final ValueChanged<String> onEditMessage;
  final VoidCallback onOpenChat;
  final VoidCallback onSkip;
  final VoidCallback onConfirmSent;
  final VoidCallback onMarkNotSent;
  final VoidCallback onCancelNextChatCountdown;

  const MessageQueueView({
    required this.title,
    required this.channelIcon,
    required this.state,
    required this.onStop,
    required this.onOpensNextChatOnReturnChanged,
    required this.onSelectPhone,
    required this.onEditMessage,
    required this.onOpenChat,
    required this.onSkip,
    required this.onConfirmSent,
    required this.onMarkNotSent,
    required this.onCancelNextChatCountdown,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = TextTheme.of(context);
    final colorScheme = ColorScheme.of(context);
    final upNext = state.remainingAfterCurrent.toList();

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) onStop();
      },
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: Text(title),
          actions: [
            TextButton.icon(
              key: MessageQueueViewKeys.stopButton,
              style: TextButton.styleFrom(
                foregroundColor: colorScheme.onSurface,
                iconColor: colorScheme.onSurface,
              ),
              icon: const Icon(Symbols.stop),
              label: const Text('إيقاف'),
              onPressed: onStop,
            ),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsetsDirectional.only(
                  start: 16,
                  end: 16,
                  top: 4,
                  bottom: 12,
                ),
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: PassProgress(state: state),
                  ),
                  SwitchListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                    secondary: const Icon(Symbols.bolt),
                    title: Text(
                      'افتح التالية تلقائيًا عند رجوعي',
                      style: textTheme.titleSmall,
                    ),
                    value: state.opensNextChatOnReturn,
                    onChanged: onOpensNextChatOnReturnChanged,
                  ),
                  CurrentRecipientCard(
                    key: ValueKey(state.current.person.id),
                    recipient: state.current,
                    chatState: state.chatState,
                    onEditMessage: onEditMessage,
                    onSelectPhone: onSelectPhone,
                  ),
                  if (upNext.isNotEmpty)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(
                        start: 4,
                        end: 4,
                        top: 10,
                      ),
                      child: Text.rich(
                        key: MessageQueueViewKeys.upNext,
                        TextSpan(
                          children: [
                            TextSpan(
                              text: 'التالي: ',
                              style: textTheme.labelLarge,
                            ),
                            TextSpan(text: _upNextNames(upNext)),
                          ],
                        ),
                        style: textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            MessageQueueBottomBar(
              state: state,
              channelIcon: channelIcon,
              onOpenChat: onOpenChat,
              onSkip: onSkip,
              onConfirmSent: onConfirmSent,
              onMarkNotSent: onMarkNotSent,
              onCancelNextChatCountdown: onCancelNextChatCountdown,
            ),
          ],
        ),
      ),
    );
  }

  String _upNextNames(List<Recipient> upNext) {
    final shownNames = upNext
        .take(_upNextNamesShown)
        .map((recipient) => recipient.person.name)
        .join('، ');
    final othersCount = upNext.length - _upNextNamesShown;

    return switch (othersCount) {
      <= 0 => shownNames,
      1 => '$shownNames وآخر',
      2 => '$shownNames وآخران',
      <= _largestCountTakingPlural =>
        '$shownNames و${othersCount.inArabicDigits} آخرين',
      _ => '$shownNames و${othersCount.inArabicDigits} آخر',
    };
  }
}

abstract final class MessageQueueViewKeys extends WidgetKeys {
  static const Key stopButton = ValueKey((MessageQueueViewKeys, #stopButton));
  static const Key upNext = ValueKey((MessageQueueViewKeys, #upNext));
}
