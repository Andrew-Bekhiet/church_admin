import 'dart:async';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/core/services/theming_service.dart';
import 'package:church_admin/src/core/utils/date_time_extensions.dart';
import 'package:church_admin/src/core/utils/globals.dart';
import 'package:church_admin/src/core/widgets/confirmation_dialog.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/contacts/domain/models/contact_call_prompt_choice.dart';
import 'package:church_admin/src/features/contacts/domain/models/device_contact_create_outcome.dart';
import 'package:church_admin/src/features/contacts/presentation/widgets/phone_book_card.dart';
import 'package:church_admin/src/features/entity_kit/application/image_url_cache_service.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/copied_entity_property.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/copiable_property_widget.dart';
import 'package:church_admin/src/features/maps/domain/models/geomap_options.dart';
import 'package:church_admin/src/features/maps/presentation/widgets/view_geodata_map.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:church_admin/src/features/people/domain/models/person_derived_data.dart';
import 'package:flutter_contacts/flutter_contacts.dart' as contacts;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';

class PersonContactSection extends ConsumerWidget {
  static const int _maxDeviceContactPhotoMebibytes = 100;
  static const int _bytesPerKibibyte = 1024;
  static const int _maxDeviceContactPhotoBytes =
      _maxDeviceContactPhotoMebibytes * _bytesPerKibibyte * _bytesPerKibibyte;

  final Person person;

  const PersonContactSection({required this.person, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Translations.of(context).people;
    final labelSmall = Theme.of(context).textTheme.labelSmall;

    return Column(
      children: [
        if (person.nationalId != null)
          ListTile(
            title: Text(texts.fields.nationalId),
            subtitle: Text(person.nationalId?.toString() ?? ''),
          ),
        PhoneBookCard(
          owner: person,
          own: person.contacts,
          family: person.visibleFamilyContacts,
          onCall: (n, {required isFamilyNumber}) =>
              _phoneCall(context, ref, n, isFamilyNumber: isFamilyNumber),
          onAddToContacts: (n) => _contactAdd(context, ref, n, person),
        ),
        CopiablePropertyWidget(
          texts.personContactSection.addressAndLocation,
          person.address?.toString(),
          onCopied: () => AnalyticsService.I.track(
            const EntityPropertyCopy(CopiedEntityProperty.address),
          ),
          additionalOptions: [
            if (person.geolocation != null)
              IconButton(
                icon: const Icon(Symbols.location_pin),
                onPressed: () {
                  AnalyticsService.I.track(EntityMapShow(person));
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ViewGeodataMap(
                        initialPerson: person,
                        initialGeomapOptions: GeomapOptions(),
                      ),
                    ),
                  );
                },
                tooltip: texts.personContactSection.showOnMapTooltip,
              ),
          ],
        ),
        ListTile(
          title: Text(texts.fields.age),
          subtitle: switch (person.birthdate) {
            final birthdate? => Row(
              children: <Widget>[
                Expanded(
                  child: Text(birthdate.toDurationString(appendSince: false)),
                ),
                Text(
                  DateFormat('yyyy/M/d').format(birthdate),
                  style: labelSmall,
                ),
              ],
            ),
            null => null,
          },
        ),
      ],
    );
  }

  Future<void> _phoneCall(
    BuildContext context,
    WidgetRef ref,
    String number, {
    required bool isFamilyNumber,
  }) async {
    final texts = Translations.of(context).people;
    final databaseService = ref.read(databaseServiceProvider);
    final launcherService = ref.read(launcherServiceProvider);
    final phoneNumberService = ref.read(phoneNumberServiceProvider);
    final dialogChoice = await showDialog<ContactCallPromptChoice>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(texts.personContactSection.callPromptTitle),
        actions: [
          FilledButton.icon(
            key: PersonContactSectionKeys.callNowButton,
            icon: const Icon(Symbols.call),
            label: Text(texts.personContactSection.callNow),
            onPressed: () =>
                Navigator.of(context).pop(ContactCallPromptChoice.call),
          ),
          FilledButton.tonalIcon(
            key: PersonContactSectionKeys.dialerOnlyButton,
            style: Theme.of(context).filledTonalButtonStyleWorkaround,
            icon: const Icon(Symbols.dialpad),
            label: Text(texts.personContactSection.dialerOnly),
            onPressed: () =>
                Navigator.of(context).pop(ContactCallPromptChoice.dialerOnly),
          ),
        ],
      ),
    );
    final callPromptChoice = dialogChoice ?? ContactCallPromptChoice.cancel;

    await _maybeLaunchCall(
      callPromptChoice,
      () => launcherService.launchCall(
        phoneNumberService.formatInternational(number),
      ),
    );
    final isRecordingAccepted =
        callPromptChoice == ContactCallPromptChoice.call && context.mounted
        ? await _askToRecordCallDate(context)
        : null;

    AnalyticsService.I.track(
      PhoneCallFinish(
        person,
        isFamilyNumber: isFamilyNumber,
        callPromptChoice: callPromptChoice,
        isRecordingAccepted: isRecordingAccepted,
      ),
    );
    if (isRecordingAccepted != true) return;

    await databaseService.history.updatePersonLastCall(
      personId: person.id,
      lastCall: DateTime.now(),
    );

    scaffoldMessenger?.showSnackBar(
      SnackBar(content: Text(texts.personContactSection.saved)),
    );
  }

  Future<void> _maybeLaunchCall(
    ContactCallPromptChoice callPromptChoice,
    Future<void> Function() launchCall,
  ) async {
    if (callPromptChoice == ContactCallPromptChoice.cancel) return;

    if (callPromptChoice == ContactCallPromptChoice.call) {
      await Permission.phone.request();
    }
    await launchCall();
  }

  Future<bool> _askToRecordCallDate(BuildContext context) async {
    final texts = Translations.of(context).people;
    final recordLastCall = await showDialog<bool>(
      context: context,
      builder: (_) => ConfirmationDialog(
        title: texts.personContactSection.recordCallTitle,
        confirmLabel: texts.personContactSection.recordCall,
        cancelLabel: texts.personContactSection.skipRecording,
      ),
    );

    return recordLastCall == true;
  }

  Future<void> _contactAdd(
    BuildContext context,
    WidgetRef ref,
    String phone,
    Person person,
  ) async {
    final texts = Translations.of(context).people;
    final contactsService = ref.read(contactsServiceProvider);
    final imageUrlCacheService = ref.read(imageUrlCacheServiceProvider);
    if (!(await Permission.contacts.request()).isGranted) {
      AnalyticsService.I.track(
        DeviceContactCreateAttempt(
          person,
          outcome: DeviceContactCreateOutcome.permissionDenied,
        ),
      );

      return;
    }

    final nameController = TextEditingController(text: person.name);

    if (!context.mounted) return;

    final dialogResult = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(texts.personContactSection.contactNamePrompt),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(controller: nameController),
            Container(height: 10),
            Text(phone),
          ],
        ),
        actions: [
          OutlinedButton(
            key: PersonContactSectionKeys.saveContactButton,
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(texts.personContactSection.saveContact),
          ),
        ],
      ),
    );

    if (dialogResult != true) {
      AnalyticsService.I.track(
        DeviceContactCreateAttempt(
          person,
          outcome: DeviceContactCreateOutcome.cancelled,
        ),
      );

      return;
    }

    final photo = await _maybeReadDeviceContactPhotoOf(
      person,
      imageUrlCacheService,
    );
    final hasPhoto = photo != null;
    try {
      await contactsService.insertContact(
        contacts.Contact(
          name: contacts.Name(first: nameController.text),
          photo: photo,
          phones: [contacts.Phone(number: phone)],
        ),
      );
    } on Exception {
      AnalyticsService.I.track(
        DeviceContactCreateAttempt(
          person,
          outcome: DeviceContactCreateOutcome.failed,
          hasPhoto: hasPhoto,
        ),
      );
      rethrow;
    }
    AnalyticsService.I.track(
      DeviceContactCreateAttempt(
        person,
        outcome: DeviceContactCreateOutcome.created,
        hasPhoto: hasPhoto,
      ),
    );
  }

  Future<contacts.Photo?> _maybeReadDeviceContactPhotoOf(
    Person person,
    ImageUrlCacheService imageUrlCacheService,
  ) async {
    if (!person.hasImage) return null;

    final imageFile = await imageUrlCacheService.getImageFile(
      person.imageInfo,
    );
    if (imageFile.lengthSync() > _maxDeviceContactPhotoBytes) return null;

    return contacts.Photo(fullSize: await imageFile.readAsBytes());
  }
}

abstract final class PersonContactSectionKeys extends WidgetKeys {
  static const Key callNowButton = ValueKey((
    PersonContactSectionKeys,
    #callNowButton,
  ));
  static const Key dialerOnlyButton = ValueKey((
    PersonContactSectionKeys,
    #dialerOnlyButton,
  ));
  static const Key saveContactButton = ValueKey((
    PersonContactSectionKeys,
    #saveContactButton,
  ));
}
