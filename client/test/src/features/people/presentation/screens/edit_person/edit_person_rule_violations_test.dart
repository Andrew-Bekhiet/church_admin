import 'package:church_admin/src/features/entity_kit/domain/models/gender.dart';
import 'package:church_admin/src/features/families/domain/models/family.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:church_admin/src/features/meetings/domain/models/study_year.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:church_admin/src/features/people/domain/models/work_status.dart';
import 'package:church_admin/src/features/people/domain/person_edit/person_edit_intent.dart';
import 'package:church_admin/src/features/people/domain/person_edit/person_rule_violation.dart';
import 'package:church_admin/src/features/people/presentation/widgets/person/person_edit_household_section.dart';
import 'package:church_admin/src/features/people/presentation/widgets/person/person_edit_identity_section.dart';
import 'package:church_admin/src/features/people/presentation/widgets/person/person_edit_marital_status_and_type_section.dart';
import 'package:church_admin/src/features/people/presentation/widgets/person/person_edit_memberships_section.dart';
import 'package:church_admin/src/features/people/presentation/widgets/person/person_rule_violation_messages.dart';
import 'package:church_admin/src/features/places/domain/models/address.dart';
import 'package:church_admin/src/features/places/presentation/widgets/address/address_form_place_fields.dart';
import 'package:church_admin/src/features/user_management/data/models/admin_on_data.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../shown_texts.dart';
import '../../../../../utils.dart';
import 'edit_person_screen_harness.dart';

void main() {
  const family = Family(id: 'family-id', name: 'أسرة');
  const primary = Service(id: 'primary', name: 'ابتدائي');
  const kindergarten = Service(id: 'kg', name: 'حضانة');
  const address = Address(id: 'address-id', houseCode: '12');

  late EditPersonScreenHarness harness;

  setUp(() {
    harness = EditPersonScreenHarness();
  });

  tearDown(defaultTearDown);

  testWidgets(
    'saving a person nothing places shows why below the memberships',
    (
      tester,
    ) async {
      harness.install();
      await harness.open(tester, const CreateBlankPerson());
      await tester.enterText(
        find.byKey(PersonEditIdentitySectionKeys.nameField),
        'جرجس',
      );

      await harness.tapSave(tester);
      await tester.pumpAndSettle();

      const violation = NothingPlacesThePerson();
      final message = find.byKey(
        PersonRuleViolationMessagesKeys.messageFor(violation),
      );
      await harness.scrollTo(tester, message);
      expect(message, findsOneWidget);
      expect(
        tester.textIn(message),
        'يجب تحديد على الأقل واحد من الآتي:\n(العنوان - العائلة - خدمة أو أكثر - مجموعة أو أكثر)',
      );
      expect(
        tester.getTopLeft(message).dy,
        greaterThan(
          tester
              .getBottomLeft(find.byKey(PersonEditMembershipsSectionKeys.field))
              .dy,
        ),
      );
    },
  );

  testWidgets('services that do not fit the study year are explained below '
      'the memberships', (tester) async {
    harness.install();
    final student = Person(
      id: 'person-id',
      name: 'مينا',
      family: family,
      familyId: family.id,
      workStatus: WorkStatus.student,
      studyYear: StudyYear(order: 1, name: 'الأولى'),
      services: [
        Service(
          id: 'upper',
          name: 'إعدادي',
          studyYearFrom: StudyYear(order: 7, name: 'السابعة'),
        ),
      ],
    );
    await harness.open(tester, UpdatePerson(person: student));

    await harness.tapSave(tester);
    await tester.pumpAndSettle();

    const violation = ServicesOutsideStudyYear();
    final message = find.byKey(
      PersonRuleViolationMessagesKeys.messageFor(violation),
    );
    await harness.scrollTo(tester, message);
    expect(message, findsOneWidget);
    expect(
      tester.textIn(message),
      'بعض الخدمات لا تناسب السنة الدراسية للمخدوم\nيرجى تغيير السنة الدراسية او ازالة التحديد من احدى الخدمات',
    );
    expect(
      tester.getTopLeft(message).dy,
      greaterThan(
        tester
            .getBottomLeft(find.byKey(PersonEditMembershipsSectionKeys.field))
            .dy,
      ),
    );
  });

  testWidgets('an address change that cannot be combined with a move is '
      'explained below the address', (tester) async {
    harness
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
    final boy = Person(
      id: 'person-id',
      name: 'مينا',
      family: family,
      familyId: family.id,
      address: address,
      services: const [primary, kindergarten],
    );
    await harness.open(tester, UpdatePerson(person: boy));
    final houseCode = find.descendant(
      of: find.byKey(AddressFormPlaceFieldsKeys.houseCode),
      matching: find.byType(TextField),
    );
    await harness.scrollTo(tester, houseCode);
    await tester.enterText(houseCode, '34');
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

    const violation = AddressChangeBlockedByMove();
    final message = find.byKey(
      PersonRuleViolationMessagesKeys.messageFor(violation),
    );
    await harness.scrollTo(tester, message);
    expect(message, findsOneWidget);
    expect(
      tester.textIn(message),
      'لا يمكن تعديل العنوان مع نقل المخدوم خارج نطاقك في نفس الحفظ. احفظ النقل أولاً أو تراجع عن تعديل العنوان',
    );
    expect(
      tester.getTopLeft(message).dy,
      lessThan(
        tester
            .getTopLeft(find.byKey(PersonEditHouseholdSectionKeys.familyField))
            .dy,
      ),
    );
  });
}
