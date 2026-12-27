import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/widgets/confirmation_dialog.dart';
import 'package:church_admin/src/features/data_entry/domain/family_edit/family_edit_intent.dart';
import 'package:church_admin/src/features/data_entry/domain/models/address.dart';
import 'package:church_admin/src/features/data_entry/domain/models/area.dart';
import 'package:church_admin/src/features/data_entry/domain/models/family.dart';
import 'package:church_admin/src/features/data_entry/domain/models/street.dart';
import 'package:church_admin/src/features/data_entry/presentation/screens/edit_family/edit_family_screen.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/address/address_form_place_fields.dart';
import 'package:church_admin/src/features/entity_kit/presentation/screens/edit_object/edit_object_scaffold.dart';
import 'package:church_admin/src/features/entity_kit/presentation/screens/edit_object/object_save_button.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/move_out_of_sight_confirmation_dialog.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/viewable_object_widget.dart';
import 'package:church_admin/src/features/user_management/data/models/admin_on_data.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../shown_texts.dart';
import '../../../../../utils.dart';
import '../../../../entity_kit/presentation/screens/edit_object/edit_object_screen_harness.dart';

void main() {
  const shubra = Area(id: 'shubra', name: 'شبرا');
  const maadi = Area(id: 'maadi', name: 'المعادي');
  const nile = Street(id: 'nile', name: 'شارع النيل');
  const family = Family(
    id: 'family-id',
    name: 'أسرة',
    address: Address(
      id: 'address-id',
      area: shubra,
      street: nile,
    ),
  );

  late EditObjectScreenHarness harness;

  Future<void> moveToMaadiAndSave(WidgetTester tester) async {
    await harness.open(
      tester,
      const EditFamilyRoute(intent: UpdateFamily(family: family)),
      withPageBelow: true,
    );
    final areaField = find.byKey(AddressFormPlaceFieldsKeys.area);
    await harness.scrollTo(tester, areaField);
    await tester.tap(areaField);
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byKey(ViewableObjectWidgetKeys.titleFor(maadi.id)),
      ),
    );
    await tester.pumpAndSettle();
    await harness.tapSave(tester);
    await tester.pumpAndSettle();
  }

  setUp(() {
    harness = EditObjectScreenHarness()
      ..currentUser = const User(
        uid: 'me',
        name: 'خادم',
        adminOn: [AdminOnData(permissionId: 'grant', area: shubra)],
      )
      ..areasDAO.areasByStreetId[nile.id] = const [shubra, maadi]
      ..install();
    harness.areasDAO.pickableAreas = const [maadi];
  });

  tearDown(defaultTearDown);

  testWidgets('moving the family out of sight asks before saving', (
    tester,
  ) async {
    await moveToMaadiAndSave(tester);

    expect(find.byType(MoveOutOfSightConfirmationDialog), findsOneWidget);
    expect(harness.familiesDAO.updates, isEmpty);
  });

  testWidgets('declining the move keeps the editor and saves nothing', (
    tester,
  ) async {
    await moveToMaadiAndSave(tester);

    await tester.tap(find.byKey(ConfirmationDialogKeys.cancelButton));
    await tester.pumpAndSettle();

    final saveButton = tester.widget<FloatingActionButton>(
      find.byKey(ObjectSaveButtonKeys.saveButton),
    );
    expect(saveButton.onPressed, isNotNull);
    expect(harness.familiesDAO.updates, isEmpty);
  });

  testWidgets('a confirmed move is saved and leaves the family behind', (
    tester,
  ) async {
    await moveToMaadiAndSave(tester);

    await tester.tap(find.byKey(ConfirmationDialogKeys.confirmButton));
    await tester.pumpAndSettle();

    expect(
      harness.familiesDAO.updates.single.editedObject.address?.area,
      maadi,
    );
    expect(harness.routeStack, [const HomeScreenRoute()]);
  });

  testWidgets('a confirmed move announces that the family was moved', (
    tester,
  ) async {
    await moveToMaadiAndSave(tester);

    await tester.tap(find.byKey(ConfirmationDialogKeys.confirmButton));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    final savedMessage = find.byKey(EditObjectScaffoldKeys.savedMessage);
    expect(savedMessage, findsWidgets);
    expect(
      tester.textsIn(savedMessage),
      everyElement(EditFamilyScreen.movedOutOfSightMessage),
    );
  });
}
