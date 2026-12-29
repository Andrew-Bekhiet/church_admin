import 'package:church_admin/src/features/data_entry/domain/models/family.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:church_admin/src/features/data_entry/domain/person_edit/person_edit_intent.dart';
import 'package:church_admin/src/features/entity_kit/application/image_picker_service.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/photo_picker_app_bar.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/viewable_object_app_bar_photo.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../../shown_texts.dart';
import '../../../../../utils.dart';
import 'edit_person_screen_harness.dart';

void main() {
  const family = Family(id: 'family-id', name: 'أسرة');
  final person = Person(
    id: 'person-id',
    name: 'مينا',
    family: family,
    familyId: family.id,
  );

  late EditPersonScreenHarness harness;

  setUp(() {
    harness = EditPersonScreenHarness()..install();
  });

  tearDown(defaultTearDown);

  testWidgets('tapping the photo offers the camera and the gallery', (
    tester,
  ) async {
    await harness.open(
      tester,
      UpdatePerson(person: person),
      scrollPastPhoto: false,
    );

    expect(find.byKey(PhotoPickerAppBarKeys.emptyPhoto), findsOneWidget);
    await tester.tap(find.byKey(ViewableObjectAppBarPhotoKeys.tappablePhoto));
    await tester.pumpAndSettle();

    expect(
      tester.textIn(find.byKey(ImagePickerSourceSheetKeys.camera)),
      'الكاميرا',
    );
    expect(
      tester.textIn(find.byKey(ImagePickerSourceSheetKeys.gallery)),
      'من المعرض',
    );
  });

  testWidgets('an existing person can have the photo deleted', (tester) async {
    await harness.open(
      tester,
      UpdatePerson(person: person),
      scrollPastPhoto: false,
    );

    expect(find.byKey(PhotoPickerAppBarKeys.emptyPhoto), findsOneWidget);
    await tester.tap(find.byKey(ViewableObjectAppBarPhotoKeys.tappablePhoto));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ImagePickerSourceSheetKeys.deletePhoto));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ImagePickerSourceSheetKeys.confirmDeletePhoto));
    await tester.pumpAndSettle();
    await harness.tapSave(tester);

    expect(harness.functions.deletedPhotos, [
      (table: 'persons', id: person.id),
    ]);
  });

  testWidgets('a person that is not saved yet has no photo to delete', (
    tester,
  ) async {
    await harness.open(
      tester,
      const CreatePersonInFamily(family: family),
      scrollPastPhoto: false,
    );

    expect(find.byKey(PhotoPickerAppBarKeys.emptyPhoto), findsOneWidget);
    await tester.tap(find.byKey(ViewableObjectAppBarPhotoKeys.tappablePhoto));
    await tester.pumpAndSettle();

    expect(find.byKey(ImagePickerSourceSheetKeys.deletePhoto), findsNothing);
    expect(
      tester.textIn(find.byKey(ImagePickerSourceSheetKeys.camera)),
      'الكاميرا',
    );
  });
}
