import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_cohort_header.dart';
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

  const serviceCohort = CoreCohort(
    id: 'cohort-3',
    ref: 'svc:service-1',
    name: 'خدمة ابتدائي',
    kind: CoreCohortKind.service,
    deleted: false,
  );
  const servantsCohort = CoreCohort(
    id: 'cohort-4',
    ref: 'svc:service-1:servants',
    name: 'خدام خدمة ابتدائي',
    kind: CoreCohortKind.servants,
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
    testWidgets('on a 390dp phone the count arriving does not move the '
        'buttons', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      Future<double> heightWith(int? memberCount) async {
        await SpiritualNotebookTestApp.pump(
          tester,
          ServantCohortHeader(
            // Short enough that the buttons fit beside it until the count
            // widens the line under it.
            cohort: const CoreCohort(
              id: 'cohort-1',
              ref: 'cls:class-1',
              name: 'رابعة',
              kind: CoreCohortKind.classCohort,
              deleted: false,
            ),
            memberCount: memberCount,
            onOpenRules: () {},
          ),
        );
        await tester.pumpAndSettle();

        return tester.getSize(find.byType(ServantCohortHeader)).height;
      }

      final before = await heightWith(null);

      expect(await heightWith(12), before);
    });

    testWidgets('on a 360dp phone a long class name stands above both '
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
      expect(
        tester.getRect(find.byKey(ServantCohortHeaderKeys.kindLine)).bottom,
        lessThanOrEqualTo(
          tester.getRect(find.byKey(ServantCohortHeaderKeys.rulesButton)).top,
        ),
      );
    });

    for (final (count, words) in const [
      (1, 'فصل، مخدوم واحد'),
      (2, 'فصل، مخدومين'),
      (3, 'فصل، ٣ مخدومين'),
      (11, 'فصل، ١١ مخدوم'),
    ]) {
      testWidgets('counts $count members as «$words»', (tester) async {
        await SpiritualNotebookTestApp.pump(
          tester,
          ServantCohortHeader(cohort: classCohort, memberCount: count),
        );

        expect(kindLineOf(tester), words);
      });
    }

    for (final (count, words) in const [
      (1, 'متابعة الخدام، خادم واحد'),
      (2, 'متابعة الخدام، خادمين'),
      (3, 'متابعة الخدام، ٣ خدام'),
      (11, 'متابعة الخدام، ١١ خادم'),
    ]) {
      testWidgets('counts the $count of a servants cohort as «$words»', (
        tester,
      ) async {
        await SpiritualNotebookTestApp.pump(
          tester,
          ServantCohortHeader(cohort: servantsCohort, memberCount: count),
        );

        expect(kindLineOf(tester), words);
      });
    }

    testWidgets('a service still counts «مخدومين»', (tester) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        const ServantCohortHeader(cohort: serviceCohort, memberCount: 3),
      );

      expect(kindLineOf(tester), 'خدمة، ٣ مخدومين');
    });

    testWidgets('on a 320dp phone with large text, both buttons keep their '
        'words', (tester) async {
      tester.view
        ..physicalSize = const Size(320, 640)
        ..devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await SpiritualNotebookTestApp.pump(
        tester,
        ServantCohortHeader(
          cohort: classCohort,
          onOpenRules: () {},
          onPickCohort: () {},
        ),
      );

      expect(tester.takeException(), isNull);
      for (final (button, words) in const [
        (ServantCohortHeaderKeys.rulesButton, 'قانون الفصل'),
        (ServantCohortHeaderKeys.cohortSwitcher, 'تغيير'),
      ]) {
        expect(
          tester
              .widget<Text>(
                find.descendant(
                  of: find.byKey(button),
                  matching: find.byType(Text),
                ),
              )
              .data,
          words,
        );
      }
    });

    testWidgets('on a wide phone the buttons stand beside a short name', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(640, 360)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await SpiritualNotebookTestApp.pump(
        tester,
        ServantCohortHeader(
          cohort: classCohort,
          onOpenRules: () {},
          onPickCohort: () {},
        ),
      );

      expect(
        tester.getRect(find.byKey(ServantCohortHeaderKeys.cohortSwitcher)).top,
        lessThan(
          tester.getRect(find.byKey(ServantCohortHeaderKeys.kindLine)).bottom,
        ),
      );
    });
  });
}
