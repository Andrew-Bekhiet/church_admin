import 'package:church_admin/src/features/contacts/domain/models/family_phone_contact.dart';
import 'package:church_admin/src/features/contacts/domain/models/phone_contact.dart';
import 'package:church_admin/src/features/contacts/domain/models/phone_contact_error.dart';
import 'package:church_admin/src/features/contacts/domain/models/phone_contact_label.dart';
import 'package:church_admin/src/features/data_entry/application/person_edit/person_form_controller.dart';
import 'package:church_admin/src/features/data_entry/domain/address/address_field_error.dart';
import 'package:church_admin/src/features/data_entry/domain/models/address.dart';
import 'package:church_admin/src/features/data_entry/domain/models/family.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person_type.dart';
import 'package:church_admin/src/features/data_entry/domain/person_edit/person_edit_intent.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../fakes/fake_areas_dao.dart';
import 'person_form_controller_fixture.dart';

void main() {
  const shubraAddress = Address(
    area: PersonFormControllerFixture.shubra,
    street: PersonFormControllerFixture.nileStreet,
    houseCode: '4',
  );
  const maadiAddress = Address(
    area: PersonFormControllerFixture.maadi,
    houseCode: '9',
  );
  const personAddress = Address(
    area: PersonFormControllerFixture.shubra,
    houseCode: '4',
  );
  const father = PersonType(id: 'father', name: 'أب');
  const startingFamily = Family(
    id: 'starting',
    name: 'عائلة شبرا',
    address: shubraAddress,
  );
  const otherFamily = Family(
    id: 'other',
    name: 'عائلة المعادي',
    address: maadiAddress,
  );

  late PersonFormControllerFixture fixture;

  setUp(() => fixture = PersonFormControllerFixture());

  PersonFormController updateOfStartingFamilyMember() =>
      fixture.controllerOfUpdate(
        Person(
          id: 'p',
          name: 'مينا',
          family: startingFamily,
          address: personAddress,
        ),
      );

  group('choosing another family', () {
    test('carries that family address to the person', () {
      final controller = updateOfStartingFamilyMember();

      controller.household.family.setValue(otherFamily);

      expect(controller.household.editedAddress, maadiAddress);
    });

    test('shows that family address in the address form', () {
      final controller = updateOfStartingFamilyMember();

      controller.household.family.setValue(otherFamily);

      expect(controller.household.address.toAddress(), maadiAddress);
    });

    test('makes the address read-only', () {
      final controller = updateOfStartingFamilyMember();

      controller.household.family.setValue(otherFamily);

      expect(controller.household.canEditFamilyAddress, isFalse);
      expect(controller.household.address.street.value.readOnly, isTrue);
    });

    test('forgets the saved family contacts', () {
      final controller = fixture.controllerOfUpdate(
        Person(
          id: 'p',
          name: 'مينا',
          family: startingFamily,
          familyContacts: const [
            FamilyPhoneContact(
              contact: PhoneContact(id: 'c', phone: '0100'),
              role: PersonType(id: 'father', name: 'أب'),
            ),
          ],
        ),
      );

      controller.household.family.setValue(otherFamily);

      expect(controller.household.savedFamilyContacts, isEmpty);
    });
  });

  group('choosing the family the person started with again', () {
    PersonFormController controllerAfterLeavingStartingFamily() {
      final controller = fixture.controllerOfUpdate(
        Person(
          id: 'p',
          name: 'مينا',
          family: startingFamily,
          address: personAddress,
          familyContacts: const [
            FamilyPhoneContact(
              contact: PhoneContact(id: 'c', phone: '0100'),
              role: PersonType(id: 'father', name: 'أب'),
            ),
          ],
        ),
      );
      controller.household.family.setValue(otherFamily);
      controller.household.family.setValue(startingFamily);

      return controller;
    }

    test('restores the address the person had', () {
      final controller = controllerAfterLeavingStartingFamily();

      expect(controller.household.editedAddress, personAddress);
    });

    test('makes the address editable again', () {
      final controller = controllerAfterLeavingStartingFamily();

      expect(controller.household.canEditFamilyAddress, isTrue);
      expect(controller.household.address.street.value.readOnly, isFalse);
    });

    test('restores the saved family contacts', () {
      final controller = controllerAfterLeavingStartingFamily();

      expect(controller.household.savedFamilyContacts, hasLength(1));
    });
  });

  group('creating a person', () {
    test('lets the address be edited while there is no family', () {
      final controller = fixture.controllerFor(const CreateBlankPerson());

      expect(controller.household.canEditFamilyAddress, isTrue);
    });

    test('keeps the preset family when it is chosen again', () {
      final controller = fixture.controllerFor(
        const CreatePersonInFamily(family: startingFamily),
      );

      controller.household.family.setValue(otherFamily);
      controller.household.family.setValue(startingFamily);

      expect(controller.household.family.fieldValue, startingFamily);
    });

    test('keeps the last family address after the family is cleared', () {
      final controller = fixture.controllerFor(
        const CreatePersonInFamily(family: startingFamily),
      );
      controller.household.family.setValue(otherFamily);

      controller.household.family.setValue(null);

      expect(controller.household.editedAddress, maadiAddress);
      expect(controller.household.canEditFamilyAddress, isTrue);
    });

    test('shows the address form even without a family', () {
      final controller = fixture.controllerFor(const CreateBlankPerson());

      expect(controller.household.showsAddress, isTrue);
    });
  });

  group('updating a person', () {
    test('hides the address form while there is no family', () {
      final controller = fixture.controllerOfUpdate(
        Person(id: 'p', name: 'مينا', address: personAddress),
      );

      expect(controller.household.showsAddress, isFalse);
    });

    test('allows family numbers only with a family', () {
      final controller = fixture.controllerOfUpdate(
        Person(id: 'p', name: 'مينا', address: personAddress),
      );
      expect(controller.household.canHaveFamilyNumbers, isFalse);

      controller.household.family.setValue(otherFamily);

      expect(controller.household.canHaveFamilyNumbers, isTrue);
    });
  });

  group('a family number typed before there is a family', () {
    test('stops being an error once a family is chosen', () {
      final controller = fixture.controllerOfUpdate(
        Person(id: 'p', name: 'مينا', address: personAddress),
      );
      controller.phones.add(const RolePhoneContactLabel(father));
      final number = controller.phones.contacts.fieldValue.single.phone
        ..setValue('01003333333');
      expect(number.error, PhoneContactError.roleNeedsFamily);

      controller.household.family.setValue(otherFamily);

      expect(number.error, isNull);
    });
  });

  group('creating a person without a family', () {
    test('allows family numbers once an address is there', () {
      final controller = fixture.controllerFor(
        const CreatePersonOnStreet(
          street: PersonFormControllerFixture.nileStreet,
        ),
      );

      expect(controller.household.canHaveFamilyNumbers, isTrue);
    });
  });

  group('street and area validation', () {
    late FakeAreasDAO areas;

    setUp(() {
      areas = FakeAreasDAO()
        ..areasByStreetId[PersonFormControllerFixture.nileStreet.id] = const [
          PersonFormControllerFixture.shubra,
        ];
    });

    test(
      'fails validation when the household street does not belong to the area',
      () async {
        final controller = fixture.controllerFor(
          const CreatePersonOnStreet(
            street: PersonFormControllerFixture.nileStreet,
          ),
          areas: areas,
        );
        controller.identity.name.setValue('مينا');
        controller.household.address.area.setValue(
          PersonFormControllerFixture.maadi,
        );

        expect(await controller.validate(), isFalse);
        expect(
          controller.household.address.street.value.error,
          AddressFieldError.streetNotInArea,
        );
      },
    );

    test(
      'passes validation when the household street belongs to the area',
      () async {
        final controller = fixture.controllerFor(
          const CreatePersonOnStreet(
            street: PersonFormControllerFixture.nileStreet,
          ),
          areas: areas,
        );
        controller.identity.name.setValue('مينا');
        controller.household.address.area.setValue(
          PersonFormControllerFixture.shubra,
        );

        expect(await controller.validate(), isTrue);
        expect(controller.household.address.street.value.error, isNull);
      },
    );
  });
}
