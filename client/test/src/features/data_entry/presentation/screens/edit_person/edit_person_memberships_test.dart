import 'package:church_admin/src/features/data_entry/domain/models/family.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:church_admin/src/features/data_entry/domain/models/service.dart';
import 'package:church_admin/src/features/data_entry/domain/person_edit/person_edit_intent.dart';
import 'package:church_admin/src/features/data_entry/presentation/screens/edit_person/edit_person_save_button.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/person/memberships_summary.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/person/person_edit_memberships_section.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/person_service_selection_page.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/viewable_object_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../shown_texts.dart';
import '../../../../../utils.dart';
import 'edit_person_screen_harness.dart';

void main() {
  const family = Family(id: 'family-id', name: 'أسرة');
  const primary = Service(id: 'primary', name: 'ابتدائي');
  final person = Person(
    id: 'person-id',
    name: 'مينا',
    family: family,
    familyId: family.id,
  );

  late EditPersonScreenHarness harness;

  String? primaryTitle(WidgetTester tester) =>
      tester.textIn(find.byKey(ViewableObjectWidgetKeys.titleFor(primary.id)));

  setUp(() {
    harness = EditPersonScreenHarness()..install();
  });

  tearDown(defaultTearDown);

  testWidgets('a person without services or groups says so', (tester) async {
    await harness.open(tester, UpdatePerson(person: person));

    expect(
      tester.textIn(find.byKey(MembershipsSummaryKeys.empty)),
      'لا يوجد خدمات أو مجموعات',
    );
  });

  testWidgets("the person's services are listed", (tester) async {
    await harness.open(
      tester,
      UpdatePerson(person: person.copyWith(services: const [primary])),
    );

    expect(primaryTitle(tester), primary.name);
    expect(find.byKey(MembershipsSummaryKeys.empty), findsNothing);
  });

  testWidgets('a spinner shows while the saved memberships load', (
    tester,
  ) async {
    await harness.open(
      tester,
      UpdatePerson(person: person),
      membershipsLoaded: false,
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('the spinner goes away once the memberships have loaded', (
    tester,
  ) async {
    await harness.open(
      tester,
      UpdatePerson(person: person),
      membershipsLoaded: false,
    );

    harness.persons.respondWithSavedMemberships(null);
    await tester.pumpAndSettle();

    expect(find.byKey(EditPersonSaveButtonKeys.saveButton), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('a service picked on the selection page joins the memberships', (
    tester,
  ) async {
    harness.services.pickableServices = const [primary];
    await harness.open(tester, UpdatePerson(person: person));
    final memberships = find.byKey(PersonEditMembershipsSectionKeys.field);
    await tester.ensureVisible(memberships);
    await tester.pumpAndSettle();

    await tester.tap(memberships);
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(PersonServiceSelectionPageKeys.checkboxFor(primary.id)),
    );
    await tester.pump();
    await tester.tap(find.byKey(PersonServiceSelectionPageKeys.confirmButton));
    await tester.pumpAndSettle();

    expect(find.byType(PersonServiceSelectionPage), findsNothing);
    expect(primaryTitle(tester), primary.name);
  });

  testWidgets(
    "the person's service shows ticked on the first frame the selection page "
    'lists it',
    (tester) async {
      harness.services.pickableServices = const [primary];
      await harness.open(
        tester,
        UpdatePerson(person: person.copyWith(services: const [primary])),
      );
      const framesForThePageToList = 30;
      final memberships = find.byKey(PersonEditMembershipsSectionKeys.field);
      final primaryBox = find.byKey(
        PersonServiceSelectionPageKeys.checkboxFor(primary.id),
      );
      await tester.ensureVisible(memberships);
      await tester.pumpAndSettle();

      await tester.tap(memberships);
      for (
        int frame = 0;
        frame < framesForThePageToList && primaryBox.evaluate().isEmpty;
        frame++
      ) {
        await tester.pump();
      }

      expect(tester.widget<Checkbox>(primaryBox).value, isTrue);
    },
  );

  testWidgets('the services loaded late are listed', (tester) async {
    await harness.open(
      tester,
      UpdatePerson(person: person),
      membershipsLoaded: false,
    );

    harness.persons.respondWithSavedMemberships(
      person.copyWith(services: const [primary]),
    );
    await tester.pumpAndSettle();

    expect(primaryTitle(tester), primary.name);
  });
}
