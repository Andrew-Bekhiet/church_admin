import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/bulk_actions/application/current_chat_state.dart';
import 'package:church_admin/src/features/bulk_actions/domain/models/recipient.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/widgets/queue/recipient_message_editor.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/widgets/queue/recipient_phone_tile.dart';
import 'package:church_admin/src/features/contacts/domain/models/phone_contact.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/image_object_widget.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class CurrentRecipientCard extends StatelessWidget {
  final Recipient recipient;
  final CurrentChatState chatState;
  final Widget? openFailedNotice;
  final ValueChanged<String> onEditMessage;
  final ValueChanged<PhoneContact> onSelectPhone;
  final VoidCallback onCancelNextChatCountdown;

  const CurrentRecipientCard({
    required this.recipient,
    required this.chatState,
    required this.openFailedNotice,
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
                                  Translations.of(context)
                                      .bulkActions
                                      .currentRecipient
                                      .chatOpened,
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
            ?openFailedNotice,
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
}
