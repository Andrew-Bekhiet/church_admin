import 'package:church_admin/src/features/data_entry/domain/models/address.dart';
import 'package:church_admin/src/features/data_entry/domain/models/area.dart';
import 'package:church_admin/src/features/data_entry/domain/models/family.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:church_admin/src/features/data_entry/domain/models/street.dart';
import 'package:church_admin/src/features/data_entry/domain/models/viewable_with_id.dart';
import 'package:church_admin/src/features/data_entry/domain/person_edit/person_edit_intent.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/address/address_form_place_fields.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/person/person_edit_household_section.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/viewable_object_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../utils.dart';
import 'edit_person_screen_harness.dart';

void main() {
  const street = Street(id: 'street-id', name: 'شارع');
  const area = Area(id: 'area-id', name: 'منطقة');
  const family = Family(id: 'family-id', name: 'أسرة');
  const otherFamily = Family(
    id: 'other-family-id',
    name: 'أسرة أخرى',
    address: Address(id: 'other-address-id', houseCode: '56'),
  );
  final person = Person(
    id: 'person-id',
    name: 'مينا',
    family: family,
    familyId: family.id,
    address: const Address(
      id: 'address-id',
      houseCode: '12',
      street: street,
      area: area,
    ),
  );

  late EditPersonScreenHarness harness;

  Finder houseCodeField() => find.descendant(
    of: find.byKey(AddressFormPlaceFieldsKeys.houseCode),
    matching: find.byType(TextField),
  );

  Finder familyItem(String id) => find.byWidgetPredicate(
    (widget) => switch (widget) {
      ViewableObjectWidget(object: ViewableWithID(id: final objectId)) =>
        objectId == id,
      _ => false,
    },
  );

  setUp(() {
    harness = EditPersonScreenHarness();
    harness.families.families = const [family, otherFamily];
    harness.areas.areasByStreetId[street.id] = const [area];
    harness.install();
  });

  tearDown(defaultTearDown);

  testWidgets("saving an existing person saves the family's edited address", (
    tester,
  ) async {
    await harness.open(tester, UpdatePerson(person: person));

    await harness.scrollTo(tester, houseCodeField());
    await tester.enterText(houseCodeField(), '34');
    await harness.tapSave(tester);

    expect(harness.persons.updatedPeople.single.address?.houseCode, '34');
  });

  testWidgets("moving a person to another family leaves that family's "
      'address read-only', (tester) async {
    await harness.open(tester, UpdatePerson(person: person));

    await harness.scrollTo(
      tester,
      find.byKey(PersonEditHouseholdSectionKeys.familyField),
    );
    await tester.tap(find.byKey(PersonEditHouseholdSectionKeys.familyField));
    await tester.pumpAndSettle();
    await tester.tap(familyItem(otherFamily.id));
    await tester.pumpAndSettle();

    await harness.scrollTo(tester, houseCodeField());

    expect(tester.widget<TextField>(houseCodeField()).enabled, isFalse);
  });
}
