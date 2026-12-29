import 'package:church_admin/src/features/spiritual_notebook/domain/models/servant_class_tab.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/cohort_questions_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_class_tabs.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_cohort_content.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/class_requests_harness.dart';
import '../../support/fake_core_server.dart';

void main() {
  const firstClass = ClassRequestsHarness.firstClass;
  const servants = ClassRequestsHarness.servants;
  final firstClassQuestions = '/v1/cohorts/${firstClass.id}/questions';
  final servantsQuestions = '/v1/cohorts/${servants.id}/questions';
  const questionKey = 'q_00000001';

  late ClassRequestsHarness harness;

  FakeCoreReply oneQuestion() => const FakeCoreReply(200, {
    'items': [
      {
        'key': questionKey,
        'question': {'text': 'اتعلمت إيه؟', 'visibility': 'shared'},
        'weekdays': [0],
        'cohort_name': 'رابعة',
      },
    ],
  });

  setUpAll(ClassRequestsHarness.registerFallbacks);
  setUp(() {
    harness = ClassRequestsHarness();
    harness.questionsServer
      ..reply(firstClassQuestions, [oneQuestion()])
      ..reply(servantsQuestions, [oneQuestion()]);
  });
  tearDown(() => harness.close());

  Finder tabOf(ServantClassTab tab) =>
      find.byKey(ServantClassTabsKeys.tabFor(tab));
  Finder question() =>
      find.byKey(CohortQuestionsViewKeys.questionFor(questionKey));
  double right(WidgetTester tester, ServantClassTab tab) =>
      tester.getCenter(tabOf(tab)).dx;

  group("«فصلي»'s «الإجابات»", () {
    testWidgets('comes second, and lists the questions once tapped', (
      tester,
    ) async {
      await harness.pumpScreen(
        tester,
        isQuestionsFlagOn: true,
        hasCoreQuestions: true,
      );

      await harness.openTab(tester, ServantClassTab.answers);

      expect(question(), findsOneWidget);
      expect(
        right(tester, ServantClassTab.followUp),
        greaterThan(right(tester, ServantClassTab.answers)),
      );
      expect(
        right(tester, ServantClassTab.answers),
        greaterThan(right(tester, ServantClassTab.requests)),
      );
    });

    testWidgets('is reached by a swipe from «المتابعة»', (tester) async {
      await harness.pumpScreen(
        tester,
        isQuestionsFlagOn: true,
        hasCoreQuestions: true,
      );

      // The page under the bar: the loading shape's own middle is off screen.
      await tester.dragFrom(
        tester.getRect(find.byKey(ServantClassTabsKeys.bar)).bottomCenter +
            const Offset(0, 60),
        const Offset(600, 0),
      );
      // The page's spring outlasts one settle.
      await harness.settle(tester);
      await harness.settle(tester);

      expect(question(), findsOneWidget);
    });

    testWidgets('is absent for a servant without questions, who is asked '
        'nothing', (tester) async {
      await harness.pumpScreen(tester, isQuestionsFlagOn: true);

      expect(tabOf(ServantClassTab.answers), findsNothing);
      expect(tabOf(ServantClassTab.followUp), findsOneWidget);
      expect(tabOf(ServantClassTab.requests), findsOneWidget);
      expect(tabOf(ServantClassTab.people), findsOneWidget);
      expect(
        harness.questionsServer.requestsTo(firstClassQuestions),
        isEmpty,
      );
    });

    testWidgets('is absent while follow-up is off', (tester) async {
      await harness.pumpScreen(
        tester,
        isQuestionsFlagOn: true,
        hasCoreQuestions: true,
        followUpOn: false,
      );

      expect(tabOf(ServantClassTab.answers), findsNothing);
      expect(
        harness.questionsServer.requestsTo(firstClassQuestions),
        isEmpty,
      );
    });

    testWidgets('stands beside «المتابعة» alone for a servants cohort', (
      tester,
    ) async {
      await harness.pumpScreen(
        tester,
        isQuestionsFlagOn: true,
        hasCoreQuestions: true,
        cohorts: const [servants, firstClass],
      );

      await harness.openTab(tester, ServantClassTab.answers);

      expect(question(), findsOneWidget);
      expect(tabOf(ServantClassTab.followUp), findsOneWidget);
      expect(tabOf(ServantClassTab.requests), findsNothing);
      expect(tabOf(ServantClassTab.people), findsNothing);
    });

    testWidgets('that goes while he stands on it gives way to the first tab', (
      tester,
    ) async {
      await harness.pumpScreen(
        tester,
        isQuestionsFlagOn: true,
        hasCoreQuestions: true,
      );
      await harness.openTab(tester, ServantClassTab.answers);

      harness.stubProfile(hasCoreQuestions: false);
      await harness.bootstrap.load(force: true);
      await harness.settle(tester);

      expect(tabOf(ServantClassTab.answers), findsNothing);
      expect(question(), findsNothing);
      expect(find.byKey(ServantCohortContentKeys.loading), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('fits a small phone with large text', (tester) async {
      tester.view
        ..physicalSize = const Size(320, 568)
        ..devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await harness.pumpScreen(
        tester,
        isQuestionsFlagOn: true,
        hasCoreQuestions: true,
      );

      await harness.openTab(tester, ServantClassTab.answers);

      expect(question(), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    for (final width in const [360.0, 320.0]) {
      testWidgets('keeps every label at its size on a phone '
          '${width.toInt()} wide', (tester) async {
        tester.view
          ..physicalSize = Size(width, 700)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await harness.pumpScreen(
          tester,
          isQuestionsFlagOn: true,
          hasCoreQuestions: true,
        );

        for (final tab in ServantClassTab.values) {
          final label = find.byKey(ServantClassTabsKeys.labelFor(tab));
          expect(
            tester.getRect(label).width,
            moreOrLessEquals(tester.getSize(label).width),
          );
        }
      });
    }

    testWidgets('on a small phone with large text, keeps every label at its '
        'size and a swipe reaches the last', (tester) async {
      tester.view
        ..physicalSize = const Size(320, 568)
        ..devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await harness.pumpScreen(
        tester,
        isQuestionsFlagOn: true,
        hasCoreQuestions: true,
      );

      for (final tab in ServantClassTab.values) {
        final label = find.byKey(ServantClassTabsKeys.labelFor(tab));
        expect(
          tester.getRect(label).width,
          moreOrLessEquals(tester.getSize(label).width),
        );
      }
      await tester.drag(
        find.byKey(ServantClassTabsKeys.bar),
        const Offset(900, 0),
      );
      await harness.settle(tester);

      final last = tester.getRect(tabOf(ServantClassTab.values.last));
      expect(last.left, greaterThanOrEqualTo(0));
      expect(last.right, lessThanOrEqualTo(320));
    });

    testWidgets('shares a wide screen equally with the other tabs', (
      tester,
    ) async {
      await harness.pumpScreen(
        tester,
        isQuestionsFlagOn: true,
        hasCoreQuestions: true,
      );

      expect(
        [
          for (final tab in ServantClassTab.values) right(tester, tab),
        ],
        [700, 500, 300, 100],
      );
    });
  });
}
