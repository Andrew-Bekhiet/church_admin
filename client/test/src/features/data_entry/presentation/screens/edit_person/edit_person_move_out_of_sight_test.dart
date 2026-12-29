import 'package:church_admin/src/core/widgets/confirmation_dialog.dart';
import 'package:church_admin/src/features/data_entry/domain/models/family.dart';
import 'package:church_admin/src/features/data_entry/domain/models/gender.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:church_admin/src/features/data_entry/domain/models/service.dart';
import 'package:church_admin/src/features/data_entry/domain/person_edit/person_edit_intent.dart';
import 'package:church_admin/src/features/data_entry/presentation/screens/edit_person/edit_person_save_button.dart';
import 'package:church_admin/src/features/data_entry/presentation/screens/edit_person/edit_person_screen.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/person/person_edit_marital_status_and_type_section.dart';
import 'package:church_admin/src/features/user_management/data/models/admin_on_data.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../shown_texts.dart';
import '../../../../../utils.dart';
import 'edit_person_screen_harness.dart';

void main() {
  const primary = Service(id: 'primary', name: 'ابتدائي');
  const family = Family(id: 'family-id', name: 'أسرة');
  const confirmationTitle = 'لن تتمكن من رؤية البيانات بعد الحفظ';
  final boy = Person(
    id: 'person-id',
    name: 'مينا',
    family: family,
    familyId: family.id,
    services: const [primary],
  );

  late EditPersonScreenHarness harness;

  Future<void> makeGirlAndSave(WidgetTester tester) async {
    await harness.open(tester, UpdatePerson(person: boy), withPageBelow: true);
    await harness.scrollTo(
      tester,
      find.byKey(
        PersonEditMaritalStatusAndTypeSectionKeys.genderLabelFor(Gender.female),
      ),
    );
    await tester.tap(
      find.byKey(
        PersonEditMaritalStatusAndTypeSectionKeys.genderLabelFor(Gender.female),
      ),
    );
    await tester.pumpAndSettle();
    await harness.tapSave(tester);
    await tester.pumpAndSettle();
  }

  setUp(() {
    harness = EditPersonScreenHarness()
      ..currentUser = const User(
        uid: 'me',
        name: 'خادم',
        adminOn: [
          AdminOnData(
            permissionId: 'grant',
            service: primary,
            serviceGender: Gender.male,
          ),
        ],
      )
      ..install();
  });

  tearDown(defaultTearDown);

  testWidgets('saving a change that hides the person asks for confirmation', (
    tester,
  ) async {
    await makeGirlAndSave(tester);

    expect(
      tester.textIn(find.byKey(ConfirmationDialogKeys.title)),
      confirmationTitle,
    );
    expect(harness.persons.updatedPeople, isEmpty);
  });

  testWidgets('the save button stays disabled while the confirmation shows', (
    tester,
  ) async {
    await makeGirlAndSave(tester);

    final saveButton = tester.widget<FloatingActionButton>(
      find.byKey(EditPersonSaveButtonKeys.saveButton),
    );

    expect(saveButton.onPressed, isNull);
  });

  testWidgets(
    'cancelling the confirmation keeps the screen and saves nothing',
    (
      tester,
    ) async {
      await makeGirlAndSave(tester);

      await tester.tap(find.byKey(ConfirmationDialogKeys.cancelButton));
      await tester.pumpAndSettle();

      expect(find.byKey(EditPersonSaveButtonKeys.saveButton), findsOneWidget);
      expect(harness.persons.updatedPeople, isEmpty);
    },
  );

  testWidgets('confirming saves the change and leaves the person behind', (
    tester,
  ) async {
    await makeGirlAndSave(tester);

    await tester.tap(find.byKey(ConfirmationDialogKeys.confirmButton));
    await tester.pumpAndSettle();

    expect(harness.persons.updatedPeople.single.gender, Gender.female);
    expect(find.byKey(EditPersonSaveButtonKeys.saveButton), findsNothing);
    expect(find.byKey(EditPersonScreenHarnessKeys.openButton), findsOneWidget);
  });

  testWidgets('confirming announces that the person was moved', (tester) async {
    await makeGirlAndSave(tester);

    await tester.tap(find.byKey(ConfirmationDialogKeys.confirmButton));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    final savedMessage = find.byKey(EditPersonScreenKeys.savedMessage);
    expect(savedMessage, findsWidgets);
    expect(
      tester.textsIn(savedMessage),
      everyElement('تم نقل المخدوم'),
    );
  });
}
