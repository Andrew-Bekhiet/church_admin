import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/features/data_entry/domain/models/area.dart';
import 'package:church_admin/src/features/data_entry/domain/street_edit/street_edit_intent.dart';
import 'package:church_admin/src/features/data_entry/presentation/screens/edit_street/edit_street_screen.dart';
import 'package:church_admin/src/features/entity_kit/domain/object_edit/object_edit_error.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../../shown_texts.dart';
import '../../../../../utils.dart';
import '../../../../entity_kit/presentation/screens/edit_object/edit_object_screen_harness.dart';

void main() {
  const shubra = Area(id: 'shubra', name: 'شبرا');

  late EditObjectScreenHarness harness;

  setUp(() {
    harness = EditObjectScreenHarness()..install();
  });

  tearDown(defaultTearDown);

  testWidgets('a street added from an area is saved in that area', (
    tester,
  ) async {
    await harness.open(
      tester,
      const EditStreetRoute(intent: CreateStreetInArea(area: shubra)),
    );

    await tester.enterText(harness.nameField, 'شارع النيل');
    await harness.tapSave(tester);
    await tester.pumpAndSettle();

    expect(harness.streetsDAO.createdObjects.single.areas, [shubra]);
  });

  testWidgets('saving a street without an area shows why and saves nothing', (
    tester,
  ) async {
    await harness.open(tester, const EditStreetRoute());

    await tester.enterText(harness.nameField, 'شارع النيل');
    await harness.tapSave(tester);
    await tester.pumpAndSettle();

    expect(
      tester.errorIn(find.byKey(EditStreetScreenKeys.areasField)),
      ObjectEditError.areaRequired.message,
    );
    expect(harness.streetsDAO.createdObjects, isEmpty);
  });
}
