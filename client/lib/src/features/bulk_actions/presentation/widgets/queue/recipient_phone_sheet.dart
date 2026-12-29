import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/bulk_actions/domain/models/recipient.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/widgets/queue/labelled_phone.dart';
import 'package:church_admin/src/features/contacts/domain/models/phone_contact.dart';
import 'package:material_ui/material_ui.dart';

class RecipientPhoneSheet extends StatelessWidget {
  static Future<PhoneContact?> show(
    BuildContext context, {
    required Recipient recipient,
  }) => showModalBottomSheet<PhoneContact>(
    context: context,
    showDragHandle: true,
    useSafeArea: true,
    isScrollControlled: true,
    builder: (_) => RecipientPhoneSheet(recipient: recipient),
  );

  final Recipient recipient;

  const RecipientPhoneSheet({required this.recipient, super.key});

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).bulkActions;
    final textTheme = TextTheme.of(context);
    final colorScheme = ColorScheme.of(context);
    final groups = [
      (
        headingKey: RecipientPhoneSheetKeys.ownHeading,
        heading: texts.phoneSheet.ownHeading,
        options: [
          for (final contact in recipient.ownContacts)
            (phone: contact, label: contact.label),
        ],
      ),
      (
        headingKey: RecipientPhoneSheetKeys.familyHeading,
        heading: texts.phoneSheet.familyHeading,
        options: [
          for (final familyContact in recipient.familyContacts)
            (
              phone: familyContact.contact,
              label: familyContact.maybeLabelledRole,
            ),
        ],
      ),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsetsDirectional.only(bottom: 24),
      child: RadioGroup<PhoneContact>(
        groupValue: recipient.selectedPhone,
        onChanged: Navigator.of(context).pop,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                texts.phoneSheet.question(firstName: recipient.firstName),
                style: textTheme.titleLarge,
              ),
            ),
            for (final (:headingKey, :heading, :options) in groups)
              if (options.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsetsDirectional.only(
                    start: 20,
                    end: 20,
                    top: 10,
                  ),
                  child: Text(
                    heading,
                    key: headingKey,
                    style: textTheme.labelMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                for (final (:phone, :label) in options)
                  RadioListTile<PhoneContact>(
                    key: RecipientPhoneSheetKeys.optionFor(phone),
                    value: phone,
                    selected: phone == recipient.selectedPhone,
                    selectedTileColor: colorScheme.secondaryContainer,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                    title: LabelledPhone(
                      label: label,
                      phone: phone.phone,
                      phoneColor: colorScheme.onSurface,
                    ),
                  ),
              ],
          ],
        ),
      ),
    );
  }
}

abstract final class RecipientPhoneSheetKeys extends WidgetKeys {
  static const Key ownHeading = ValueKey((
    RecipientPhoneSheetKeys,
    #ownHeading,
  ));
  static const Key familyHeading = ValueKey((
    RecipientPhoneSheetKeys,
    #familyHeading,
  ));

  static Key optionFor(PhoneContact phone) =>
      ValueKey((RecipientPhoneSheetKeys, #optionFor, phone.id));
}
