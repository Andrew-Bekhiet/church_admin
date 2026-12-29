import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/features/data_entry/domain/models/address.dart';
import 'package:church_admin/src/features/data_entry/domain/models/area.dart';
import 'package:church_admin/src/features/data_entry/domain/models/family.dart';
import 'package:church_admin/src/features/data_entry/domain/models/store.dart';
import 'package:church_admin/src/features/data_entry/domain/models/street.dart';
import 'package:church_admin/src/features/data_entry/domain/store_edit/store_edit_intent.dart';
import 'package:church_admin/src/features/data_entry/presentation/screens/edit_store/edit_store_screen.dart';
import 'package:church_admin/src/features/entity_kit/domain/object_edit/object_edit_error.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_single_object_selection_field.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../../shown_texts.dart';
import '../../../../../utils.dart';
import '../../../../entity_kit/presentation/screens/edit_object/edit_object_screen_harness.dart';

void main() {
  const area = Area(id: 'area-id', name: 'منطقة');
  const street = Street(id: 'street-id', name: 'شارع');
  const family = Family(
    id: 'family-id',
    name: 'أسرة',
    address: Address(
      area: area,
      street: street,
    ),
  );
  const storedStore = Store(
    id: 'store-id',
    name: 'محل',
    address: Address(
      id: 'address-id',
      area: area,
      street: street,
    ),
    family: family,
    familyId: 'family-id',
  );

  late EditObjectScreenHarness harness;

  setUp(() {
    harness = EditObjectScreenHarness()
      ..areasDAO.areasByStreetId[street.id] = const [area]
      ..install();
  });

  tearDown(defaultTearDown);

  testWidgets("a store added from a family is saved as that family's", (
    tester,
  ) async {
    await harness.open(
      tester,
      EditStoreRoute(
        intent: UpdateStore(store: storedStore.copyWith(name: '')),
      ),
    );

    await tester.enterText(harness.nameField, 'صيدلية');
    await harness.tapSave(tester);
    await tester.pumpAndSettle();

    expect(harness.storesDAO.updates.single.editedObject.familyId, family.id);
  });

  testWidgets('a store with neither a family nor a location shows why and '
      'is not saved', (tester) async {
    await harness.open(
      tester,
      const EditStoreRoute(intent: UpdateStore(store: storedStore)),
    );

    final clearFamily = find.descendant(
      of: find.byKey(EditStoreScreenKeys.familyField),
      matching: find.byKey(AdvancedSingleObjectSelectionFieldKeys.clearButton),
    );
    await harness.scrollTo(tester, clearFamily);
    await tester.tap(clearFamily);
    await harness.tapSave(tester);
    await tester.pumpAndSettle();

    expect(
      tester.errorIn(find.byKey(EditStoreScreenKeys.familyField)),
      ObjectEditError.familyOrLocationRequired.message,
    );
    expect(harness.storesDAO.updates, isEmpty);
  });
}
