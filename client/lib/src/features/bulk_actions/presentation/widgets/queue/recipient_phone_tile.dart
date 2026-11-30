import 'dart:async';

import 'package:church_admin/church_admin.dart';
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
    final textTheme = TextTheme.of(context);
    final colorScheme = ColorScheme.of(context);
    final phone = recipient.selectedPhone;
    if (phone == null) return const SizedBox.shrink();

    final hasOpenFailed = chatState == CurrentChatState.failedToOpen;
    final canPickAnotherNumber =
        recipient.phones.length > 1 && chatState != CurrentChatState.open;
    final label = [
      ?recipient.selectedPhoneLabel,
      if (hasOpenFailed) 'لم يُفتح',
    ].join(' · ');
    final accentColor = hasOpenFailed
        ? colorScheme.error
        : colorScheme.onSurfaceVariant;

    final details = Row(
      spacing: 12,
      children: [
        Icon(Symbols.call, color: accentColor),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (label.isNotEmpty)
                Text(
                  label,
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              Text(
                phone.phone,
                key: RecipientPhoneTileKeys.phoneFor(recipient.person),
                textDirection: TextDirection.ltr,
                style: textTheme.titleMedium,
              ),
            ],
          ),
        ),
        if (canPickAnotherNumber) ...[
          Text(
            hasOpenFailed
                ? 'جرّب رقمًا آخر'
                : '${(recipient.phones.indexOf(phone) + 1).inArabicDigits} '
                      'من ${recipient.phones.length.inArabicDigits}',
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
