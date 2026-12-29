import 'dart:async';

import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/features/home/presentation/widgets/home_my_class_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_summary.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../fakes/fake_feature_flags_repo.dart';
import '../../../../utils.dart';
import '../../support/home_core_fixture.dart';
import '../../support/home_screen_harness.dart';

void main() {
  const firstClass = HomeCoreFixture.myClass;
  const secondClass = CoreCohort(
    id: 'cohort-2',
    ref: 'grp:class-2',
    name: 'تانية ثانوي بنين',
    kind: CoreCohortKind.classCohort,
    deleted: false,
  );
  const offline = CoreNetworkException(message: 'Offline');

  late HomeScreenHarness harness;
  late CohortSummary secondSummary;

  setUp(() {
    harness = HomeScreenHarness()
      ..reduceMotion = true
      ..signInAs(HomeCoreFixture.servant)
      ..featureFlags = FakeFeatureFlagsRepo(
        enableSpiritualNotebookSupervision: true,
      )
      ..core.cohorts = const [firstClass, secondClass];
    secondSummary = CohortSummary.fromJson({
      'cohort_id': secondClass.id,
      'day': harness.core.classSummary.day,
      'items': [
        for (final person in ['person-3', 'person-4', 'person-5'])
          {'person_ref': person, 'linked': true},
      ],
    });
  });

  tearDown(defaultTearDown);

  String textOf(WidgetTester tester, Key key) =>
      tester.widget<Text>(find.byKey(key)).data ?? '';

  Iterable<String> figuresShown(WidgetTester tester) => [
    HomeMyClassCardKeys.membersValue,
    HomeMyClassCardKeys.completeTodayValue,
    HomeMyClassCardKeys.thirstyValue,
  ].map((key) => textOf(tester, key));

  Iterable<String> figuresOf(CohortSummary summary) => [
    summary.items.length,
    summary.completedTodayCount,
    summary.thirstyCount,
  ].map((count) => count.inArabicDigits);

  Future<void> moveToSecondClass(WidgetTester tester) async {
    harness.container
        .read(spiritualNotebookBootstrapCubitProvider)
        .selectCohort(secondClass);
    await tester.pumpAndSettle();
  }

  group('«فصلي» moved to another class while follow-up is on', () {
    testWidgets("shows none of the previous class's figures while the new "
        'ones load', (tester) async {
      harness.core.classSummaryAnswers[secondClass.id] = Completer();
      await harness.pump(tester);
      expect(find.byKey(HomeMyClassCardKeys.members), findsOneWidget);

      await moveToSecondClass(tester);

      expect(textOf(tester, HomeMyClassCardKeys.className), secondClass.name);
      expect(find.byKey(HomeMyClassCardKeys.members), findsNothing);

      await harness.unmount(tester);
    });

    testWidgets("shows none of the previous class's figures when the new "
        "class's fail to load", (tester) async {
      final secondAnswer = Completer<CohortSummary>();
      harness.core.classSummaryAnswers[secondClass.id] = secondAnswer;
      await harness.pump(tester);
      await moveToSecondClass(tester);

      secondAnswer.completeError(offline);
      await tester.pumpAndSettle();

      expect(textOf(tester, HomeMyClassCardKeys.className), secondClass.name);
      expect(find.byKey(HomeMyClassCardKeys.members), findsNothing);

      await harness.unmount(tester);
    });

    testWidgets("keeps the new class's figures when the previous class's "
        'answer comes after them', (tester) async {
      final firstAnswer = Completer<CohortSummary>();
      final secondAnswer = Completer<CohortSummary>();
      harness.core.classSummaryAnswers
        ..[firstClass.id] = firstAnswer
        ..[secondClass.id] = secondAnswer;
      await harness.pump(tester);
      await moveToSecondClass(tester);

      secondAnswer.complete(secondSummary);
      await tester.pumpAndSettle();
      firstAnswer.complete(harness.core.classSummary);
      await tester.pumpAndSettle();

      expect(figuresShown(tester), figuresOf(secondSummary));

      await harness.unmount(tester);
    });
  });

  group('«فصلي» left on the servants he follows, while follow-up is on', () {
    testWidgets('the card opens the class it names', (tester) async {
      harness.core.cohorts = const [
        firstClass,
        HomeCoreFixture.servantsCohort,
      ];
      await harness.pump(tester);
      harness.container
          .read(spiritualNotebookBootstrapCubitProvider)
          .selectCohort(
            HomeCoreFixture.servantsCohort,
          );
      await tester.pumpAndSettle();
      final named = textOf(tester, HomeMyClassCardKeys.className);

      await harness.openSummarySection(tester, HomeMyClassCardKeys.className);

      expect(harness.currentLocation, ServantClassRoute.routePath);
      expect(
        harness.container
            .read(spiritualNotebookBootstrapCubitProvider)
            .state
            .selectedCohort
            ?.name,
        named,
      );

      await harness.unmount(tester);
    });
  });
}
