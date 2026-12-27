import 'package:church_admin/src/features/data_entry/application/store_edit/store_form_controller.dart';
import 'package:church_admin/src/features/data_entry/domain/models/address.dart';
import 'package:church_admin/src/features/data_entry/domain/models/area.dart';
import 'package:church_admin/src/features/data_entry/domain/models/family.dart';
import 'package:church_admin/src/features/data_entry/domain/models/store.dart';
import 'package:church_admin/src/features/data_entry/domain/models/street.dart';
import 'package:church_admin/src/features/data_entry/domain/object_edit/object_edit_error.dart';
import 'package:church_admin/src/features/data_entry/domain/store_edit/store_edit_intent.dart';
import 'package:church_admin/src/features/maps/data/models/spatial.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../fakes/fake_address_form_services.dart';
import '../../../../fakes/fake_areas_dao.dart';
import '../../../../fakes/in_memory_families_dao.dart';

void main() {
  const family = Family(id: 'family', name: 'عائلة');
  const shubra = Area(id: 'shubra', name: 'شبرا');
  const nile = Street(id: 'nile', name: 'شارع النيل');
  const placedAddress = Address(
    id: 'address',
    area: shubra,
    street: nile,
  );
  const storedStore = Store(
    id: 'store',
    name: 'محل',
    address: placedAddress,
    family: family,
    familyId: 'family',
  );

  late FakeAreasDAO areas;

  setUp(() {
    areas = FakeAreasDAO()..areasByStreetId[nile.id] = const [shubra];
  });

  StoreFormController controllerFor(StoreEditIntent intent) {
    final controller = StoreFormController(
      intent: intent,
      familiesDAO: InMemoryFamiliesDAO(),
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

  test('an untouched store is saved unchanged', () {
    expect(
      controllerFor(const UpdateStore(store: storedStore)).toObject(),
      storedStore,
    );
  });

  test('a store with neither a family nor a location is refused', () async {
    final controller = controllerFor(
      const UpdateStore(store: storedStore),
    );

    controller.family.setValue(null);

    expect(await controller.validate(), isFalse);
    expect(controller.family.error, ObjectEditError.familyOrLocationRequired);
  });

  test('a located store needs no family', () async {
    final controller = controllerFor(const UpdateStore(store: storedStore));
    controller.family.setValue(null);

    controller.address.geolocation.setValue(const Point(30, 31));

    expect(await controller.validate(), isTrue);
  });

  test('the chosen family is saved as responsible for the store', () {
    final controller = controllerFor(const CreateBlankStore());
    const other = Family(id: 'other', name: 'أخرى');

    controller.family.setValue(other);

    expect(controller.toObject().familyId, other.id);
  });
}
