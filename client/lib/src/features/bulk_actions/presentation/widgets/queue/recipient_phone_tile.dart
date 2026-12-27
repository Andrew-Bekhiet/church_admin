import 'dart:async';

import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/bulk_actions/application/current_chat_state.dart';
import 'package:church_admin/src/features/bulk_actions/domain/models/recipient.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/widgets/queue/labelled_phone.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/widgets/queue/recipient_phone_sheet.dart';
import 'package:church_admin/src/features/contacts/domain/models/phone_contact.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class RecipientPhoneTile extends StatelessWidget {
  final Recipient recipient;
  final CurrentChatState chatState;
  final ValueChanged<PhoneContact> onSelectPhone;
  final VoidCallback onCancelNextChatCountdown;

  const RecipientPhoneTile({
    required this.recipient,
    required this.chatState,
    required this.onSelectPhone,
    required this.onCancelNextChatCountdown,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).bulkActions;
    final textTheme = TextTheme.of(context);
    final colorScheme = ColorScheme.of(context);
    final phone = recipient.selectedPhone;
    if (phone == null) return const SizedBox.shrink();

    final hasOpenFailed = chatState == CurrentChatState.failedToOpen;
    final canPickAnotherNumber =
        recipient.phones.length > 1 && chatState != CurrentChatState.open;
    final label = [
      ?recipient.selectedPhoneLabel,
      if (hasOpenFailed) texts.phoneTile.openFailed,
    ].join(' · ');
    final accentColor = hasOpenFailed
        ? colorScheme.error
        : colorScheme.onSurfaceVariant;

    final details = Row(
      spacing: 12,
      children: [
        Icon(Symbols.call, color: accentColor),
        Expanded(
          child: LabelledPhone(
            label: label.isNotEmpty ? label : null,
            phone: phone.phone,
            phoneKey: RecipientPhoneTileKeys.phoneFor(recipient.person),
          ),
        ),
        if (canPickAnotherNumber) ...[
          Text(
            hasOpenFailed
                ? texts.phoneTile.tryAnother
                : texts.phoneTile.position(
                    index: (recipient.phones.indexOf(phone) + 1).inArabicDigits,
                    total: recipient.phones.length.inArabicDigits,
                  ),
            style: textTheme.labelLarge?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          Icon(Symbols.unfold_more, color: colorScheme.onSurfaceVariant),
        ],
      ],
    );

    if (!canPickAnotherNumber) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: details,
      );
    }

    return Material(
      color: colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: hasOpenFailed ? colorScheme.error : colorScheme.primary,
          width: hasOpenFailed ? 2 : 1.5,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: RecipientPhoneTileKeys.pickerFor(recipient.person),
        onTap: () => unawaited(_pickPhone(context)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: details,
          ),
        ),
      ),
    );
  }

  Future<void> _pickPhone(BuildContext context) async {
    onCancelNextChatCountdown();
    final picked = await RecipientPhoneSheet.show(
      context,
      recipient: recipient,
    );
    if (picked != null && context.mounted) onSelectPhone(picked);
  }
}

abstract final class RecipientPhoneTileKeys extends WidgetKeys {
  static Key phoneFor(Person person) =>
      ValueKey((RecipientPhoneTileKeys, #phoneFor, person.id));

  static Key pickerFor(Person person) =>
      ValueKey((RecipientPhoneTileKeys, #pickerFor, person.id));
}
