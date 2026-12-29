import 'package:church_admin/src/features/bulk_actions/domain/models/person_message_fields.dart';
import 'package:church_admin/src/features/contacts/domain/models/family_phone_contact.dart';
import 'package:church_admin/src/features/contacts/domain/models/phone_contact.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:church_admin/src/features/message_templates/domain/models/message_template.dart';
import 'package:collection/collection.dart';
import 'package:equatable/equatable.dart';

class Recipient with Equatable {
  final Person person;
  final List<PhoneContact> ownContacts;
  final List<FamilyPhoneContact> familyContacts;
  final PhoneContact? selectedPhone;
  final RecipientStatus status;
  final String message;
  final bool isMessageCustomized;
  final bool usesFallbackChannel;

  List<PhoneContact> get phones => [
    ...ownContacts,
    ...familyContacts.map((familyContact) => familyContact.contact),
  ];

  String? get selectedPhoneLabel {
    final selectedFamilyContact = familyContacts.firstWhereOrNull(
      (familyContact) => familyContact.contact.phone == selectedPhone?.phone,
    );

    return selectedFamilyContact?.maybeLabelledRole ?? selectedPhone?.label;
  }

  bool get hasPhone => selectedPhone != null;

  bool get isRemaining => hasPhone && status == RecipientStatus.pending;

  bool get isOpenFailed => status == RecipientStatus.openFailed;

  bool get isNotSentOrOpenFailed => switch (status) {
    RecipientStatus.notSent || RecipientStatus.openFailed => true,
    RecipientStatus.pending ||
    RecipientStatus.sent ||
    RecipientStatus.skipped => false,
  };

  String get firstName =>
      PersonMessageFields.firstName.getValue(person)?.toString() ?? person.name;

  @override
  List<Object?> get props => [
    person,
    ownContacts,
    familyContacts,
    selectedPhone,
    status,
    message,
    isMessageCustomized,
    usesFallbackChannel,
  ];

  const Recipient({
    required this.person,
    required this.ownContacts,
    required this.familyContacts,
    required this.selectedPhone,
    this.status = RecipientStatus.pending,
    this.message = '',
    this.isMessageCustomized = false,
    this.usesFallbackChannel = false,
  });

  factory Recipient.of(
    Person person, {
    RecipientStatus status = RecipientStatus.pending,
    String message = '',
    bool isMessageCustomized = false,
    bool usesFallbackChannel = false,
  }) {
    final ownContacts = EqualitySet<PhoneContact>.from(
      EqualityBy((contact) => contact.phone),
      person.contacts.sorted(
        (a, b) => switch ((a.isMainPhone, b.isMainPhone)) {
          (true, false) => -1,
          (false, true) => 1,
          _ => 0,
        },
      ),
    ).toList();
    final ownNumbers = ownContacts.map((contact) => contact.phone).toSet();
    final familyContacts = EqualitySet<FamilyPhoneContact>.from(
      EqualityBy((familyContact) => familyContact.contact.phone),
      person.familyContacts.whereNot(
        (familyContact) => ownNumbers.contains(familyContact.contact.phone),
      ),
    ).toList();

    return Recipient(
      person: person,
      ownContacts: ownContacts,
      familyContacts: familyContacts,
      selectedPhone:
          ownContacts.firstOrNull ?? familyContacts.firstOrNull?.contact,
      status: status,
      message: message,
      isMessageCustomized: isMessageCustomized,
      usesFallbackChannel: usesFallbackChannel,
    );
  }

  Recipient copyWith({
    PhoneContact? selectedPhone,
    RecipientStatus? status,
    String? message,
    bool? isMessageCustomized,
    bool? usesFallbackChannel,
  }) => Recipient(
    person: person,
    ownContacts: ownContacts,
    familyContacts: familyContacts,
    selectedPhone: selectedPhone ?? this.selectedPhone,
    status: status ?? this.status,
    message: message ?? this.message,
    isMessageCustomized: isMessageCustomized ?? this.isMessageCustomized,
    usesFallbackChannel: usesFallbackChannel ?? this.usesFallbackChannel,
  );

  Recipient withPhonesOf(Person fetched) => Recipient.of(
    person.copyWith(
      contacts: fetched.contacts,
      familyContacts: fetched.familyContacts,
    ),
    status: status,
    message: message,
    isMessageCustomized: isMessageCustomized,
    usesFallbackChannel: usesFallbackChannel,
  );

  Recipient withMessageFrom(MessageTemplate template) =>
      copyWith(message: template.renderFor(person));

  Recipient withCustomizedMessage(String message) =>
      copyWith(message: message, isMessageCustomized: true);

  Recipient asSent() => copyWith(status: RecipientStatus.sent);

  Recipient asNotSent() => copyWith(status: RecipientStatus.notSent);

  Recipient asNotSentIfSent() => switch (status) {
    RecipientStatus.sent => copyWith(status: RecipientStatus.notSent),
    RecipientStatus.pending ||
    RecipientStatus.notSent ||
    RecipientStatus.openFailed ||
    RecipientStatus.skipped => this,
  };

  Recipient asOpenFailed() => copyWith(status: RecipientStatus.openFailed);

  Recipient asSkippedUnlessOpenFailed() => switch (status) {
    RecipientStatus.openFailed => this,
    RecipientStatus.pending ||
    RecipientStatus.sent ||
    RecipientStatus.notSent ||
    RecipientStatus.skipped => copyWith(status: RecipientStatus.skipped),
  };
}

enum RecipientStatus { pending, sent, notSent, openFailed, skipped }
