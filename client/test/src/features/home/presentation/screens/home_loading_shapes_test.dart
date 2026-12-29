import 'dart:async';

import 'package:church_admin/src/features/home/presentation/screens/home_notebook_today_section.dart';
import 'package:church_admin/src/features/home/presentation/widgets/home_my_class_card.dart';
import 'package:church_admin/src/features/home/presentation/widgets/home_notebook_today_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_summary.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../fakes/fake_feature_flags_repo.dart';
import '../../../../utils.dart';
import '../../support/home_core_fixture.dart';
import '../../support/home_screen_harness.dart';

void main() {
  const myClass = HomeCoreFixture.myClass;
  const offline = CoreNetworkException(message: 'Offline');

  late HomeScreenHarness harness;

  setUp(() {
    harness = HomeScreenHarness()
      ..reduceMotion = true
      ..signInAs(HomeCoreFixture.servant)
      ..featureFlags = FakeFeatureFlagsRepo(
        enableSpiritualNotebookSupervision: true,
      );
  });

  tearDown(defaultTearDown);

  group("today's card on the home while it loads", () {
    final shape = find.byKey(HomeNotebookTodaySectionKeys.loading);

    testWidgets('holds its place, then gives it to the card', (tester) async {
      final answer = Completer<DayView>();
      harness.core
        ..profile = HomeCoreFixture.notebookProfile
        ..todayAnswer = answer;

      await harness.pump(tester);

      expect(shape, findsOneWidget);
      expect(find.byKey(HomeNotebookTodayCardKeys.self), findsNothing);

      answer.complete(harness.core.today);
      await tester.pumpAndSettle();

      expect(shape, findsNothing);
      expect(find.byKey(HomeNotebookTodayCardKeys.self), findsOneWidget);

      await harness.unmount(tester);
    });

    testWidgets('leaves nothing when today fails to load', (tester) async {
      final answer = Completer<DayView>();
      harness.core
        ..profile = HomeCoreFixture.notebookProfile
        ..todayAnswer = answer;
      await harness.pump(tester);
      expect(shape, findsOneWidget);

      answer.completeError(offline);
      await tester.pumpAndSettle();

      expect(shape, findsNothing);
      expect(find.byKey(HomeNotebookTodayCardKeys.self), findsNothing);

      await harness.unmount(tester);
    });

    testWidgets('never shows for a servant without the notebook', (
      tester,
    ) async {
      harness.core.todayAnswer = Completer<DayView>();

      await harness.pump(tester);

      expect(shape, findsNothing);

      await harness.unmount(tester);
    });
  });

  group("«فصلي»'s figures on the home while they load", () {
    final shape = find.byKey(HomeMyClassCardKeys.loadingFigures);

    testWidgets('hold their place, then give it to the figures', (
      tester,
    ) async {
      final answer = Completer<CohortSummary>();
      harness.core
        ..cohorts = const [myClass]
        ..classSummaryAnswers[myClass.id] = answer;

      await harness.pump(tester);

      expect(shape, findsOneWidget);
      expect(find.byKey(HomeMyClassCardKeys.members), findsNothing);
      expect(
        tester.widget<InkWell>(find.byKey(HomeMyClassCardKeys.tapTarget)).onTap,
        isNotNull,
      );

      answer.complete(harness.core.classSummary);
      await tester.pumpAndSettle();

      expect(shape, findsNothing);
      expect(find.byKey(HomeMyClassCardKeys.members), findsOneWidget);

      await harness.unmount(tester);
    });

    testWidgets('leave the card without them when they fail', (tester) async {
      final answer = Completer<CohortSummary>();
      harness.core
        ..cohorts = const [myClass]
        ..classSummaryAnswers[myClass.id] = answer;
      await harness.pump(tester);

      answer.completeError(offline);
      await tester.pumpAndSettle();

      expect(shape, findsNothing);
      expect(find.byKey(HomeMyClassCardKeys.className), findsOneWidget);

      await harness.unmount(tester);
    });
  });
}
