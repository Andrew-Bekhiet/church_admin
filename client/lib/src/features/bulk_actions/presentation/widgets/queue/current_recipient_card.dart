import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class CurrentRecipientCard extends StatelessWidget {
  final Recipient recipient;
  final CurrentChatState chatState;
  final String openFailedTitle;
  final String openFailedReason;
  final String? sendInsteadLabel;
  final Widget? sendInsteadIcon;
  final VoidCallback onSendInstead;
  final ValueChanged<String> onEditMessage;
  final ValueChanged<PhoneContact> onSelectPhone;
  final VoidCallback onCancelNextChatCountdown;

  const CurrentRecipientCard({
    required this.recipient,
    required this.chatState,
    required this.openFailedTitle,
    required this.openFailedReason,
    required this.sendInsteadLabel,
    required this.sendInsteadIcon,
    required this.onSendInstead,
    required this.onEditMessage,
    required this.onSelectPhone,
    required this.onCancelNextChatCountdown,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = TextTheme.of(context);
    final colorScheme = ColorScheme.of(context);
    final person = recipient.person;

    return Card.filled(
      color: colorScheme.secondaryContainer,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 14,
          children: [
            Row(
              spacing: 12,
              children: [
                ImageObjectWidget(person, size: 48),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        person.name,
                        key: CurrentRecipientCardKeys.name,
                        style: textTheme.headlineSmall?.copyWith(
                          color: colorScheme.onSurface,
                        ),
                      ),
                      if (chatState == CurrentChatState.open)
                        DecoratedBox(
                          key: CurrentRecipientCardKeys.chatOpened,
                          decoration: ShapeDecoration(
                            color: colorScheme.primaryContainer,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              spacing: 6,
                              children: [
                                Icon(
                                  Symbols.open_in_new,
                                  size: 14,
                                  color: colorScheme.onPrimaryContainer,
                                ),
                                Text(
                                  'فُتحت المحادثة',
                                  style: textTheme.labelMedium?.copyWith(
                                    color: colorScheme.onPrimaryContainer,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            RecipientMessageEditor(
              key: ValueKey(person.id),
              recipient: recipient,
              isLocked: chatState == CurrentChatState.open,
              showsHint: chatState == CurrentChatState.unopened,
              onChanged: onEditMessage,
              onCancelNextChatCountdown: onCancelNextChatCountdown,
            ),
            RecipientPhoneTile(
              recipient: recipient,
              chatState: chatState,
              onSelectPhone: onSelectPhone,
              onCancelNextChatCountdown: onCancelNextChatCountdown,
            ),
            if (chatState == CurrentChatState.failedToOpen)
              DecoratedBox(
                key: CurrentRecipientCardKeys.failedToOpen,
                decoration: ShapeDecoration(
                  color: colorScheme.errorContainer,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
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
                              openFailedTitle,
                              style: textTheme.titleSmall?.copyWith(
                                color: colorScheme.onErrorContainer,
                              ),
                            ),
                            Text(
                              '$openFailedReason سنسجّله «تعذّر الفتح» حتى لو '
                              'تخطيته.',
                              style: textTheme.bodyMedium?.copyWith(
                                color: colorScheme.onErrorContainer,
                              ),
                            ),
                            if (sendInsteadLabel case final sendInsteadLabel?)
                              Padding(
                                padding: const EdgeInsetsDirectional.only(
                                  top: 10,
                                ),
                                child: FilledButton.icon(
                                  key: CurrentRecipientCardKeys
                                      .sendInsteadButton,
                                  style: FilledButton.styleFrom(
                                    backgroundColor: colorScheme.surface,
                                    foregroundColor:
                                        colorScheme.onErrorContainer,
                                  ),
                                  icon: sendInsteadIcon,
                                  label: Text(sendInsteadLabel),
                                  onPressed: onSendInstead,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

abstract final class CurrentRecipientCardKeys extends WidgetKeys {
  static const Key name = ValueKey((CurrentRecipientCardKeys, #name));
  static const Key chatOpened = ValueKey((
    CurrentRecipientCardKeys,
    #chatOpened,
  ));
  static const Key failedToOpen = ValueKey((
    CurrentRecipientCardKeys,
    #failedToOpen,
  ));
  static const Key sendInsteadButton = ValueKey((
    CurrentRecipientCardKeys,
    #sendInsteadButton,
  ));
}
