import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_spiritual_notebook.dart';

void main() {
  const groupCohort = CoreCohort(
    id: 'cohort-2',
    ref: 'grp:group-1',
    name: 'أسرة مارمرقس',
    kind: CoreCohortKind.group,
    deleted: false,
  );
  const classCohort = CoreCohort(
    id: 'cohort-1',
    ref: 'cls:class-1',
    name: 'فصل رابعة',
    kind: CoreCohortKind.classCohort,
    deleted: false,
  );

  String kindLineOf(WidgetTester tester) =>
      tester.widget<Text>(find.byKey(ServantCohortHeaderKeys.kindLine)).data ??
      '';

  group('ServantCohortHeader', () {
    testWidgets('names a group a group, not a class or a service', (
      tester,
    ) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        const ServantCohortHeader(cohort: groupCohort),
      );

      expect(kindLineOf(tester), 'مجموعة');
    });

    testWidgets('counts the members once they are known', (tester) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        const ServantCohortHeader(cohort: classCohort, memberCount: 12),
      );

      expect(kindLineOf(tester), 'فصل، ١٢ مخدوم');
    });

    for (final (kind, label) in const [
      (CoreCohortKind.classCohort, 'قانون الفصل'),
      (CoreCohortKind.service, 'قانون الخدمة'),
      (CoreCohortKind.servants, 'قانون الخدام'),
    ]) {
      testWidgets('a ${kind.wireName} cohort names its rules «$label»', (
        tester,
      ) async {
        await SpiritualNotebookTestApp.pump(
          tester,
          ServantCohortHeader(
            cohort: CoreCohort(
              id: 'cohort-1',
              ref: 'ref-1',
              name: 'فصل رابعة',
              kind: kind,
              deleted: false,
            ),
            onOpenRules: () {},
          ),
        );

        expect(
          tester
              .widget<Text>(
                find.descendant(
                  of: find.byKey(ServantCohortHeaderKeys.rulesButton),
                  matching: find.byType(Text),
                ),
              )
              .data,
          label,
        );
      });
    }

    testWidgets('a group has no rules of its own to open', (tester) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        ServantCohortHeader(cohort: groupCohort, onOpenRules: () {}),
      );

      expect(find.byKey(ServantCohortHeaderKeys.rulesButton), findsNothing);
    });
    testWidgets('on a 360dp phone a long class name keeps room beside both '
        'buttons', (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await SpiritualNotebookTestApp.pump(
        tester,
        ServantCohortHeader(
          cohort: const CoreCohort(
            id: 'cohort-1',
            ref: 'cls:class-1',
            name: 'فصل رابعة ابتدائي بنين كنيسة مارمرقس',
            kind: CoreCohortKind.classCohort,
            deleted: false,
          ),
          onOpenRules: () {},
          onPickCohort: () {},
        ),
      );

      expect(
        tester.getSize(find.byKey(ServantCohortHeaderKeys.name)).width,
        greaterThanOrEqualTo(360 / 3),
      );
    });
  });
}
