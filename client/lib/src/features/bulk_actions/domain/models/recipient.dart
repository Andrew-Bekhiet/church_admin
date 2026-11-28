import 'package:church_admin/church_admin.dart';
import 'package:collection/collection.dart';
import 'package:equatable/equatable.dart';

class Recipient with Equatable {
  final Person person;
  final List<PhoneContact> phones;
  final PhoneContact? selectedPhone;
  final RecipientStatus status;
  final String message;
  final bool isMessageCustomized;

  bool get hasPhone => selectedPhone != null;

  bool get isRemaining => hasPhone && status == RecipientStatus.pending;

  String get firstName =>
      PersonMessageFields.firstName.getValue(person)?.toString() ?? person.name;

  @override
  List<Object?> get props => [
    person,
    phones,
    selectedPhone,
    status,
    message,
    isMessageCustomized,
  ];

  const Recipient({
    required this.person,
    required this.phones,
    required this.selectedPhone,
    this.status = RecipientStatus.pending,
    this.message = '',
    this.isMessageCustomized = false,
  });

  factory Recipient.of(Person person) {
    final phones = EqualitySet<PhoneContact>.from(
      EqualityBy((contact) => contact.phone),
      [
        ...person.contacts.sorted(
          (a, b) => switch ((a.isMainPhone, b.isMainPhone)) {
            (true, false) => -1,
            (false, true) => 1,
            _ => 0,
          },
        ),
        ...person.familyContacts.map((familyContact) => familyContact.contact),
      ],
    ).toList();

    return Recipient(
      person: person,
      phones: phones,
      selectedPhone: phones.firstOrNull,
    );
  }

  Recipient copyWith({
    PhoneContact? selectedPhone,
    RecipientStatus? status,
    String? message,
    bool? isMessageCustomized,
  }) => Recipient(
    person: person,
    phones: phones,
    selectedPhone: selectedPhone ?? this.selectedPhone,
    status: status ?? this.status,
    message: message ?? this.message,
    isMessageCustomized: isMessageCustomized ?? this.isMessageCustomized,
  );

  bool isOwnPhone(PhoneContact phone) =>
      person.contacts.any((own) => own.phone == phone.phone);

  String? labelWithRelativeRoleOf(PhoneContact phone) {
    final familyContact = person.familyContacts.firstWhereOrNull(
      (relative) => relative.contact.phone == phone.phone,
    );
    final isRelativesOnlyPhone = familyContact != null && !isOwnPhone(phone);
    if (!isRelativesOnlyPhone) return phone.label;

    return [familyContact.role.name, ?phone.label].join(' · ');
  }

  Recipient withMessageFrom(MessageTemplate template) =>
      copyWith(message: template.renderFor(person));

  Recipient withCustomizedMessage(String message) =>
      copyWith(message: message, isMessageCustomized: true);

  Recipient asSent() => copyWith(status: RecipientStatus.sent);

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
