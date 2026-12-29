import 'package:church_admin/src/core/services/theming_service.dart';
import 'package:church_admin/src/features/families/domain/models/family.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:church_admin/src/features/people/domain/person_edit/person_edit_intent.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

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

  testWidgets("the person's color leaves the screen in the app's theme", (
    tester,
  ) async {
    await harness.open(
      tester,
      UpdatePerson(person: person.copyWith(color: Colors.teal)),
    );

    expect(
      Theme.of(
        tester.element(find.byType(Scaffold).first),
      ).colorScheme.primary,
      ThemingService.getDefault(
        isDark: false,
        greatFeastTheme: false,
      ).colorScheme.primary,
    );
  });
}
