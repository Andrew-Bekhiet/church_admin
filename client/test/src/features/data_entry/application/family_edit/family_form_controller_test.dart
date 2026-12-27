import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/features/contacts/domain/models/phone_contact_label.dart';
import 'package:church_admin/src/features/data_entry/application/family_edit/family_form_controller.dart';
import 'package:church_admin/src/features/data_entry/domain/address/address_field_error.dart';
import 'package:church_admin/src/features/data_entry/domain/family_edit/family_edit_intent.dart';
import 'package:church_admin/src/features/data_entry/domain/models/address.dart';
import 'package:church_admin/src/features/data_entry/domain/models/area.dart';
import 'package:church_admin/src/features/data_entry/domain/models/family.dart';
import 'package:church_admin/src/features/data_entry/domain/models/martial_status.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person_type.dart';
import 'package:church_admin/src/features/data_entry/domain/models/street.dart';
import 'package:church_admin/src/features/entity_kit/domain/object_edit/object_edit_error.dart';
import 'package:church_admin/src/features/history/data/models/last_recorded_by_info.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../fakes/fake_address_form_services.dart';
import '../../../../fakes/fake_areas_dao.dart';
import '../../../../fakes/fake_logging_service.dart';
import '../../../../fakes/in_memory_families_dao.dart';
import '../../../../fakes/recording_analytics_provider.dart';

void main() {
  const shubra = Area(id: 'shubra', name: 'شبرا');
  const nile = Street(id: 'nile', name: 'شارع النيل');
  const parent = Family(id: 'parent', name: 'عائلة الأب');
  const child = Family(id: 'child', name: 'عائلة الابن');
  const storedFamily = Family(
    id: 'family',
    name: 'عائلة',
    address: Address(id: 'address', area: shubra, street: nile),
    status: MartialStatus.widowed,
    deceasedSpouseName: 'مينا',
  );

  late FakeAreasDAO areas;

  setUp(() {
    areas = FakeAreasDAO()..areasByStreetId[nile.id] = const [shubra];
  });

  FamilyFormController controllerFor(FamilyEditIntent intent) {
    final controller = FamilyFormController(
      intent: intent,
      familiesDAO: InMemoryFamiliesDAO(),
      analyticsService: AnalyticsService([
        RecordingAnalyticsProvider(),
      ], FakeLoggingService()),
      addressServices: FakeAddressFormServices.backedBy(
        areas: areas,
      ),
      currentUserId: 'me',
    );
    addTearDown(() {
      if (!controller.isDisposed) controller.dispose();
    });

    return controller;
  }

  FamilyFormController controllerOfStoredFamily() =>
      controllerFor(const UpdateFamily(family: storedFamily));

  test('an untouched family is saved unchanged', () {
    expect(controllerOfStoredFamily().toObject(), storedFamily);
  });

  test('a family cannot be saved without an area and a street', () async {
    final controller = controllerFor(const CreateBlankFamily());
    controller.name.setValue('عائلة');

    expect(await controller.validate(), isFalse);
  });

  test('a family cannot be its own parent', () async {
    final controller = controllerOfStoredFamily();

    controller.parents.setValue({storedFamily});

    expect(await controller.validate(), isFalse);
    expect(controller.parents.error, ObjectEditError.familyIsItsOwnParent);
  });

  test('a family cannot be its own child', () async {
    final controller = controllerOfStoredFamily();

    controller.children.setValue({storedFamily});

    expect(await controller.validate(), isFalse);
    expect(controller.children.error, ObjectEditError.familyIsItsOwnChild);
  });

  group("the deceased spouse's name", () {
    test('is saved without surrounding spaces', () {
      final controller = controllerOfStoredFamily();

      controller.deceasedSpouseName.setValue('  جرجس ');

      expect(controller.toObject().deceasedSpouseName, 'جرجس');
    });

    test('is asked for only while the family is widowed', () {
      final controller = controllerOfStoredFamily();

      controller.status.setValue(MartialStatus.married);

      expect(controller.isWidowed, isFalse);
    });
  });

  test("the father's visit is recorded as a father's visit", () {
    final controller = controllerOfStoredFamily();
    final visitedAt = DateTime(2026, 10);

    controller.lastFatherVisit.setValue(visitedAt);

    expect(
      controller.toObject().lastFatherVisit,
      LastRecordedByInfo(
        time: visitedAt,
        recordedBy: 'me',
        isFatherVisit: true,
      ),
    );
  });

  test('the phone numbers from the contacts editor are saved', () {
    final controller = controllerOfStoredFamily();
    const father = PersonType(id: 'father', name: 'الأب');
    const phone = '+201001111111';

    controller.phones.add(const RolePhoneContactLabel(father));
    controller.phones.contacts.fieldValue.single.phone.setValue(phone);

    expect(
      controller.toObject().contacts.map(
        (contact) => (contact.contact.phone, contact.role),
      ),
      [(phone, father)],
    );
  });

  group('loading the saved relatives', () {
    const loaded = Family(
      id: 'family',
      name: 'عائلة',
      parents: [parent],
      children: [child],
    );

    test('shows them in untouched fields', () {
      final controller = controllerOfStoredFamily()..useLoadedRelatives(loaded);

      expect(controller.parents.fieldValue, {parent});
      expect(controller.children.fieldValue, {child});
    });

    test('does not count as an edit', () {
      final controller = controllerOfStoredFamily()..useLoadedRelatives(loaded);

      expect(controller.wasModified, isFalse);
    });

    test('adds them to relatives the user chose before the load finished', () {
      final controller = controllerOfStoredFamily();
      const chosen = Family(id: 'other', name: 'أخرى');
      controller.parents.setValue({chosen});

      controller.useLoadedRelatives(loaded);

      expect(controller.parents.fieldValue, {chosen, parent});
    });

    test('drops a relative the family no longer has from untouched fields', () {
      final controller = controllerFor(
        UpdateFamily(family: storedFamily.copyWith(parents: const [child])),
      )..useLoadedRelatives(loaded);

      expect(controller.parents.fieldValue, {parent});
    });

    test('lets a removed relative be saved as removed', () {
      final controller = controllerOfStoredFamily()..useLoadedRelatives(loaded);

      controller.parents.setValue({});

      expect(controller.savedObject?.parents, [parent]);
      expect(controller.toObject().parents, isEmpty);
    });
  });

  group('street and area validation', () {
    const otherArea = Area(id: 'other', name: 'أخرى');

    test(
      'fails validation when the address street does not belong to the area',
      () async {
        final controller = controllerFor(
          const UpdateFamily(
            family: Family(
              id: 'family',
              name: 'عائلة',
              address: Address(
                id: 'address',
                area: otherArea,
                street: nile,
              ),
              status: MartialStatus.widowed,
              deceasedSpouseName: 'مينا',
            ),
          ),
        );

        expect(await controller.validate(), isFalse);
        expect(
          controller.address.street.value.error,
          AddressFieldError.streetNotInArea,
        );
      },
    );

    test(
      'passes validation when the address street belongs to the area',
      () async {
        final controller = controllerOfStoredFamily();

        expect(await controller.validate(), isTrue);
        expect(controller.address.street.value.error, isNull);
      },
    );
  });
}
