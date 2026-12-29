import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/features/contacts/application/family_roles_cubit.dart';
import 'package:church_admin/src/features/contacts/application/phone_contacts_edit/phone_contacts_form_controller.dart';
import 'package:church_admin/src/features/contacts/domain/models/phone_contact.dart';
import 'package:church_admin/src/features/contacts/domain/models/phone_contact_error.dart';
import 'package:church_admin/src/features/contacts/domain/models/phone_contact_label.dart';
import 'package:church_admin/src/features/contacts/presentation/phone_contact_error_message.dart';
import 'package:church_admin/src/features/contacts/presentation/widgets/family_phone_contact_menu_button.dart';
import 'package:church_admin/src/features/contacts/presentation/widgets/phone_contact_field.dart';
import 'package:church_admin/src/features/contacts/presentation/widgets/phone_contact_label_picker.dart';
import 'package:church_admin/src/features/contacts/presentation/widgets/phone_contacts_editor.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person_type.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../fakes/fake_logging_service.dart';
import '../../../fakes/fake_person_types_dao.dart';
import '../../../fakes/recording_analytics_provider.dart';
import '../../../material_ui_test_app.dart';
import '../../../shown_texts.dart';
import '../../../utils.dart';

void main() {
  const father = PersonType(id: 'father', name: 'الأب', isFamilyAdmin: true);
  const mother = PersonType(id: 'mother', name: 'الأم', isFamilyAdmin: true);

  const ownMain = PhoneContact(
    id: 'own-main',
    phone: '+201001111111',
    isMainPhone: true,
  );
  const ownWork = PhoneContact(
    id: 'own-work',
    phone: '+201002222222',
    label: 'عمل',
  );

  tearDown(defaultTearDown);

  Future<PhoneContactsFormController> pumpEditor(
    WidgetTester tester, {
    List<PhoneContact> own = const [ownMain, ownWork],
    bool forFamily = false,
    VoidCallback? onImportFromContacts,
  }) async {
    final analyticsService = AnalyticsService([
      RecordingAnalyticsProvider(),
    ], FakeLoggingService());
    final form =
        (forFamily
              ? FamilyPhoneContactsFormController(
                  saved: const [],
                  analyticsService: analyticsService,
                )
              : PersonPhoneContactsFormController(
                  own: own,
                  family: const [],
                  analyticsService: analyticsService,
                  newKey: () => 'new',
                ))
          ..setValidationMode(ValidationMode.onUserInteraction);
    addTearDown(form.dispose);
    final familyRoles = FamilyRolesCubit(
      FakePersonTypesDAO()..familyRoles = [father, mother],
    );
    addTearDown(familyRoles.close);
    await familyRoles.load();

    await tester.pumpWidget(
      MaterialUiTestApp.withThemeAndLocale(
        child: Scaffold(
          body: SingleChildScrollView(
            child: BlocProvider.value(
              value: familyRoles,
              child: PhoneContactsEditor(
                form: form,
                onImportFromContacts: onImportFromContacts,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    return form;
  }

  testWidgets('choosing another number as main moves the أساسي chip', (
    tester,
  ) async {
    await pumpEditor(tester);

    await tester.tap(
      find.byKey(PhoneContactFieldKeys.mainChip(ownWork.id)),
    );
    await tester.pump();

    expect(
      tester
          .widget<FilterChip>(
            find.byKey(PhoneContactFieldKeys.mainChip(ownWork.id)),
          )
          .selected,
      isTrue,
    );
    expect(
      tester
          .widget<FilterChip>(
            find.byKey(PhoneContactFieldKeys.mainChip(ownMain.id)),
          )
          .selected,
      isFalse,
    );
  });

  testWidgets("a father's number can be added straight from the family menu", (
    tester,
  ) async {
    final form = await pumpEditor(tester, own: []);

    await tester.tap(find.byKey(FamilyPhoneContactMenuButtonKeys.button));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(FamilyPhoneContactMenuButtonKeys.roleItem(father.id)),
    );
    await tester.pumpAndSettle();

    expect(
      form.contacts.fieldValue.single.label.fieldValue,
      const RolePhoneContactLabel(father),
    );
  });

  testWidgets("a number can be relabelled as a family member's", (
    tester,
  ) async {
    await pumpEditor(tester);

    await tester.tap(
      find.byKey(PhoneContactFieldKeys.labelPicker(ownWork.id)),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(PhoneContactLabelPickerKeys.roleItem(mother.id)),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(PhoneContactFieldKeys.mainChip(ownWork.id)),
      findsNothing,
    );
  });

  testWidgets('importing from contacts is offered only when the screen can '
      'import', (tester) async {
    await pumpEditor(tester, onImportFromContacts: () {});
    expect(find.byKey(PhoneContactsEditorKeys.importButton), findsOneWidget);

    await pumpEditor(tester);
    expect(find.byKey(PhoneContactsEditorKeys.importButton), findsNothing);
  });

  testWidgets('a family editor only offers family roles', (tester) async {
    await pumpEditor(tester, own: [], forFamily: true);

    expect(find.byKey(PhoneContactsEditorKeys.addButton), findsNothing);
    expect(
      find.byKey(FamilyPhoneContactMenuButtonKeys.button),
      findsOneWidget,
    );
  });

  testWidgets('an untouched saved number shows no error', (tester) async {
    await pumpEditor(tester);

    expect(
      tester.errorIn(
        find.byKey(PhoneContactFieldKeys.phoneField(ownWork.id)),
      ),
      isNull,
    );
  });

  testWidgets('a number that is not a phone number shows why while typed', (
    tester,
  ) async {
    await pumpEditor(tester);

    await tester.enterText(
      find.byKey(PhoneContactFieldKeys.phoneField(ownWork.id)),
      '0100',
    );
    await tester.pump();

    expect(
      tester.errorIn(
        find.byKey(PhoneContactFieldKeys.phoneField(ownWork.id)),
      ),
      PhoneContactError.invalidPhone.message,
    );
  });
}
