import 'package:church_admin/src/features/data_entry/domain/models/family.dart';
import 'package:church_admin/src/features/data_entry/domain/models/martial_status.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:church_admin/src/features/data_entry/domain/person_edit/person_edit_intent.dart';
import 'package:church_admin/src/features/data_entry/presentation/screens/edit_person/edit_person_save_button.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/person/person_edit_church_and_spiritual_section.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/person/person_edit_marital_status_and_type_section.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/gender.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/viewable_object_widget.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../../shown_texts.dart';
import '../../../../../utils.dart';
import 'edit_person_screen_harness.dart';

void main() {
  const family = Family(id: 'family-id', name: 'أسرة');
  final boy = Person(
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

  testWidgets('ticking servant asks where and how the person serves', (
    tester,
  ) async {
    await harness.open(tester, UpdatePerson(person: boy));
    expect(
      find.byKey(PersonEditChurchAndSpiritualSectionKeys.servingChurch),
      findsNothing,
    );

    await harness.scrollTo(
      tester,
      find.byKey(PersonEditChurchAndSpiritualSectionKeys.isServant),
    );
    await tester.tap(
      find.byKey(PersonEditChurchAndSpiritualSectionKeys.isServant),
    );
    await tester.pumpAndSettle();

    expect(
      tester.labelIn(
        find.byKey(PersonEditChurchAndSpiritualSectionKeys.servingChurch),
      ),
      'الكنيسة التي يخدم بها',
    );
    expect(
      tester.labelIn(
        find.byKey(PersonEditChurchAndSpiritualSectionKeys.serviceType),
      ),
      'نوع الخدمة',
    );
  });

  testWidgets('a man can be a shammas', (tester) async {
    await harness.open(tester, UpdatePerson(person: boy));

    expect(
      tester.textIn(
        find.byKey(PersonEditChurchAndSpiritualSectionKeys.isShammas),
      ),
      'شماس؟',
    );
  });

  testWidgets('a woman cannot be a shammas', (tester) async {
    await harness.open(
      tester,
      UpdatePerson(person: boy.copyWith(gender: Gender.female)),
    );

    expect(find.byKey(EditPersonSaveButtonKeys.saveButton), findsOneWidget);
    expect(
      find.byKey(PersonEditChurchAndSpiritualSectionKeys.isShammas),
      findsNothing,
    );
  });

  testWidgets('choosing female hides the shammas checkbox', (tester) async {
    await harness.open(tester, UpdatePerson(person: boy));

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

    expect(
      find.byKey(PersonEditChurchAndSpiritualSectionKeys.isShammas),
      findsNothing,
    );
  });

  testWidgets('ticking shammas asks for the shammas level', (tester) async {
    await harness.open(tester, UpdatePerson(person: boy));

    await harness.scrollTo(
      tester,
      find.byKey(PersonEditChurchAndSpiritualSectionKeys.isShammas),
    );
    await tester.tap(
      find.byKey(PersonEditChurchAndSpiritualSectionKeys.isShammas),
    );
    await tester.pumpAndSettle();

    expect(
      tester.labelIn(
        find.byKey(PersonEditChurchAndSpiritualSectionKeys.shammasLevel),
      ),
      'رتبة الشموسية',
    );
  });

  testWidgets('saving a shammas without a level is refused', (tester) async {
    await harness.open(tester, UpdatePerson(person: boy));
    await harness.scrollTo(
      tester,
      find.byKey(PersonEditChurchAndSpiritualSectionKeys.isShammas),
    );
    await tester.tap(
      find.byKey(PersonEditChurchAndSpiritualSectionKeys.isShammas),
    );
    await tester.pumpAndSettle();

    await harness.tapSave(tester);

    expect(harness.persons.updatedPeople, isEmpty);
    expect(
      tester.errorIn(
        find.byKey(PersonEditChurchAndSpiritualSectionKeys.shammasLevel),
      ),
      'برجاء اختيار رتبة الشموسية',
    );
  });

  testWidgets('choosing a marital status shows it', (tester) async {
    await harness.open(tester, UpdatePerson(person: boy));

    await harness.scrollTo(
      tester,
      find.byKey(PersonEditMaritalStatusAndTypeSectionKeys.martialStatusField),
    );
    await tester.tap(
      find.byKey(PersonEditMaritalStatusAndTypeSectionKeys.martialStatusField),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(ViewableObjectWidgetKeys.titleFor(MartialStatus.married.name)),
    );
    await tester.pumpAndSettle();

    expect(
      tester.textIn(
        find.byKey(
          PersonEditMaritalStatusAndTypeSectionKeys.martialStatusValue,
        ),
      ),
      MartialStatus.married.label,
    );
  });

  testWidgets('the chosen marital status is saved', (tester) async {
    await harness.open(tester, UpdatePerson(person: boy));

    await harness.scrollTo(
      tester,
      find.byKey(PersonEditMaritalStatusAndTypeSectionKeys.martialStatusField),
    );
    await tester.tap(
      find.byKey(PersonEditMaritalStatusAndTypeSectionKeys.martialStatusField),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(ViewableObjectWidgetKeys.titleFor(MartialStatus.married.name)),
    );
    await tester.pumpAndSettle();
    await harness.tapSave(tester);

    expect(
      harness.persons.updatedPeople.single.martialStatus,
      MartialStatus.married,
    );
  });
}
