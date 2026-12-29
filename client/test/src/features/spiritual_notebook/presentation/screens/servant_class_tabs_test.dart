import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/servant_class_tab.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_class_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_cohort_people_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_requests_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_class_tabs.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_cohort_content.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_requests_content.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/class_requests_harness.dart';

void main() {
  const firstClass = ClassRequestsHarness.firstClass;
  const service = ClassRequestsHarness.service;
  const servants = ClassRequestsHarness.servants;

  late ClassRequestsHarness harness;

  setUpAll(ClassRequestsHarness.registerFallbacks);
  setUp(() => harness = ClassRequestsHarness());
  tearDown(() => harness.close());

  group("«فصلي»'s tabs", () {
    testWidgets('a servants cohort has «المتابعة» alone and no bar', (
      tester,
    ) async {
      await harness.pumpScreen(tester, cohorts: const [servants, firstClass]);

      expect(find.byKey(ServantClassTabsKeys.bar), findsNothing);
      expect(find.byKey(ServantCohortContentKeys.loading), findsOneWidget);
    });

    testWidgets('while follow-up is off, a servants cohort says it is coming '
        'and reads nothing', (tester) async {
      await harness.pumpScreen(
        tester,
        followUpOn: false,
        cohorts: const [servants, firstClass],
      );

      expect(find.byKey(ServantCohortContentKeys.comingSoon), findsOneWidget);
      expect(find.byKey(ServantClassTabsKeys.bar), findsNothing);
      verifyNever(() => harness.supervisionApi.getCohortSummary(any()));
      verifyNever(() => harness.supervisionApi.getLinkRequests(any()));
    });

    testWidgets('keep the open tab when the picked cohort has it', (
      tester,
    ) async {
      await harness.pumpScreen(
        tester,
        cohorts: const [firstClass, service, servants],
      );
      await harness.openTab(tester, ServantClassTab.requests);

      await harness.pick(tester, service);

      expect(
        find.byKey(ServantRequestsViewKeys.nothingToReview),
        findsNothing,
      );
      expect(
        find.byKey(
          ServantRequestsContentKeys.sectionFor(
            ServantRequestsSection.join,
          ),
        ),
        findsOneWidget,
      );

      await harness.pick(tester, servants);

      expect(find.byKey(ServantCohortContentKeys.loading), findsOneWidget);
      expect(tester.takeException(), isNull);

      await harness.pick(tester, firstClass);

      expect(find.byKey(ServantCohortContentKeys.loading), findsOneWidget);
      expect(find.byKey(ServantClassTabsKeys.bar), findsOneWidget);
    });

    testWidgets('a class picked after a servants cohort does not open a closed '
        '«المتابعة»', (tester) async {
      await harness.pumpScreen(
        tester,
        followUpOn: false,
        cohorts: const [servants, firstClass],
      );

      await harness.pick(tester, firstClass);

      expect(find.byKey(ServantCohortPeopleViewKeys.people), findsOneWidget);
    });

    testWidgets('on a small phone with large text, every label keeps its size '
        'and a swipe reaches the last', (tester) async {
      tester.view
        ..physicalSize = const Size(320, 568)
        ..devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await harness.pumpScreen(tester, followUpOn: false);
      final last = find.byKey(
        ServantClassTabsKeys.tabFor(ServantClassTab.people),
      );

      for (final tab in const [
        ServantClassTab.followUp,
        ServantClassTab.requests,
        ServantClassTab.people,
      ]) {
        final label = find.byKey(ServantClassTabsKeys.labelFor(tab));
        expect(
          tester.getRect(label).width,
          moreOrLessEquals(tester.getSize(label).width),
        );
      }
      await tester.drag(
        find.byKey(ServantClassTabsKeys.bar),
        const Offset(600, 0),
      );
      await harness.settle(tester);

      expect(tester.getRect(last).left, greaterThanOrEqualTo(0));
      expect(tester.getRect(last).right, lessThanOrEqualTo(320));
    });

    testWidgets('on a phone held sideways with large text, the header and the '
        'tabs leave room under them', (tester) async {
      tester.view
        ..physicalSize = const Size(568, 320)
        ..devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await harness.pumpScreen(tester);

      expect(tester.takeException(), isNull);
      expect(
        tester.getRect(find.byKey(ServantClassTabsKeys.bar)).bottom,
        lessThan(320),
      );
    });

    testWidgets('are titled as following servants while a servants cohort is '
        'shown, «فصلي» otherwise', (tester) async {
      String? title() =>
          tester.widget<Text>(find.byKey(ServantClassScreenKeys.title)).data;
      await harness.pumpScreen(tester, cohorts: const [servants, firstClass]);

      expect(title(), CoreCohortKind.servants.label);

      await harness.pick(tester, firstClass);

      expect(title(), 'فصلي');
    });
  });
}
