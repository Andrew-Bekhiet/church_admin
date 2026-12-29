import 'dart:async';

import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_questions_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_visibility.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/own_answer.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/own_answers_page.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/question_to_answer.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/core_session_gate.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/own_answers_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/own_answer_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaisel/kaisel.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../utils.dart';
import '../../support/pump_spiritual_notebook.dart';
import '../../support/servant_notebook_cubit_fixture.dart';

class MockCoreQuestionsApi extends Mock implements CoreQuestionsApi {}

void main() {
  const message = OwnAnswer(
    day: '2026-12-02',
    itemKey: 'q_00000002',
    questionText: 'حاسس إن بابا يسوع عايز يقولك إيه؟',
    text: 'متخافش',
    visibility: AnswerVisibility.shared,
  );
  const later = OwnAnswer(
    day: '2026-12-20',
    itemKey: 'q_00000001',
    questionText: 'سؤال',
    text: 'طمأنتني',
    visibility: AnswerVisibility.private,
  );
  final messageCard = OwnAnswerCardKeys.selfFor('2026-12-02', 'q_00000002');
  final laterCard = OwnAnswerCardKeys.selfFor('2026-12-20', 'q_00000001');
  final day = DayView.fromJson(const {
    'day': '2026-12-02',
    'editable': true,
    'items': [
      {
        'key': 'q_00000002',
        'question': {'text': 'حاسس إن بابا يسوع عايز يقولك إيه؟'},
        'answer': {'text': 'متخافش'},
      },
    ],
  });

  late MockCoreQuestionsApi questionsApi;
  late MockCoreNotebookApi notebookApi;
  late List<QuestionToAnswer> opened;
  late Completer<void> back;

  setUp(() {
    questionsApi = MockCoreQuestionsApi();
    notebookApi = MockCoreNotebookApi();
    opened = [];
    initGlobalProviderContainer([
      coreQuestionsApiProvider.overrideWithValue(questionsApi),
      coreNotebookApiProvider.overrideWithValue(notebookApi),
    ]);
    when(
      () => questionsApi.getOwnAnswers('profile-1'),
    ).thenAnswer((_) async => const OwnAnswersPage(items: [message]));
  });
  tearDown(defaultTearDown);

  void dayAnswers(Future<DayView> Function() read) => when(
    () => notebookApi.getDay('profile-1', '2026-12-02'),
  ).thenAnswer((_) => read());

  Future<void> pumpScreen(WidgetTester tester) async {
    back = Completer<void>();
    await SpiritualNotebookTestApp.pump(
      tester,
      OwnAnswersScreen(
        profileId: 'profile-1',
        onOpenQuestion: (question) {
          opened.add(question);

          return back.future;
        },
      ),
      disableAnimations: true,
    );
    await tester.pumpAndSettle();
  }

  group('OwnAnswersScreen opening an answer', () {
    testWidgets('opens the question its day holds, and reads the answers again '
        'on coming back', (tester) async {
      dayAnswers(() async => day);
      await pumpScreen(tester);

      await tester.tap(find.byKey(messageCard));
      await tester.pumpAndSettle();
      when(() => questionsApi.getOwnAnswers('profile-1')).thenAnswer(
        (_) async => const OwnAnswersPage(items: [later, message]),
      );
      back.complete();
      await tester.pumpAndSettle();

      expect(
        [for (final question in opened) (question.day, question.itemKey)],
        [('2026-12-02', 'q_00000002')],
      );
      expect(find.byKey(laterCard), findsOneWidget);
      await tester.tap(find.byKey(messageCard));
      await tester.pumpAndSettle();
      expect(opened, hasLength(2));
    });

    testWidgets('shows it is reading, and opens once however fast it is '
        'tapped', (tester) async {
      final read = Completer<DayView>();
      dayAnswers(() => read.future);
      await pumpScreen(tester);

      await tester.tap(find.byKey(messageCard));
      await tester.pump();
      await tester.tap(find.byKey(messageCard));
      await tester.pump();
      expect(find.byKey(OwnAnswersScreenKeys.opening), findsOneWidget);
      read.complete(day);
      await tester.pumpAndSettle();

      expect(opened, hasLength(1));
      expect(find.byKey(OwnAnswersScreenKeys.opening), findsNothing);
      back.complete();
    });

    testWidgets('says when the day cannot be read, each time, and opens '
        'nothing', (tester) async {
      dayAnswers(
        () async => throw const CoreNetworkException(message: 'offline'),
      );
      await pumpScreen(tester);

      for (int i = 0; i < 2; i++) {
        await tester.tap(find.byKey(messageCard));
        await tester.pump();
        await tester.pump();
        expect(find.byKey(OwnAnswersScreenKeys.openFailed), findsOneWidget);
        ScaffoldMessenger.of(
          tester.element(find.byKey(messageCard)),
        ).removeCurrentSnackBar();
        await tester.pump();
      }

      expect(opened, isEmpty);
    });

    testWidgets('says when the day no longer holds the question', (
      tester,
    ) async {
      dayAnswers(
        () async => DayView.fromJson(const {
          'day': '2026-12-02',
          'editable': true,
          'items': <Object>[],
        }),
      );
      await pumpScreen(tester);

      await tester.tap(find.byKey(messageCard));
      await tester.pumpAndSettle();

      expect(find.byKey(OwnAnswersScreenKeys.questionGone), findsOneWidget);
      expect(opened, isEmpty);
    });

    testWidgets('opens nothing for a day read after he went back', (
      tester,
    ) async {
      final read = Completer<DayView>();
      dayAnswers(() => read.future);
      await SpiritualNotebookTestApp.pump(
        tester,
        Navigator(
          onGenerateRoute: (_) => MaterialPageRoute<void>(
            builder: (_) => OwnAnswersScreen(
              profileId: 'profile-1',
              onOpenQuestion: (question) async => opened.add(question),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(messageCard));
      await tester.pump();

      Navigator.of(tester.element(find.byKey(messageCard))).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const Scaffold()),
      );
      await tester.pump();
      read.complete(day);
      await tester.pumpAndSettle();

      expect(opened, isEmpty);
      expect(tester.takeException(), isNull);
    });

    testWidgets('from its address, opens the screen that answers', (
      tester,
    ) async {
      dayAnswers(() async => day);
      when(
        () => notebookApi.getFollowers('profile-1'),
      ).thenAnswer((_) async => const []);
      final router = KaiselRouterConfig<AppRoute>(
        initial: const OwnAnswersRoute(profileId: 'profile-1'),
        builder: (context, route) => switch (route) {
          OwnAnswersRoute() => (route.build(context) as CoreSessionGate).child,
          _ => const Scaffold(),
        },
      );
      addTearDown(router.dispose);
      await SpiritualNotebookTestApp.pump(
        tester,
        Router(routerDelegate: router.routerDelegate),
        disableAnimations: true,
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(messageCard));
      await tester.pumpAndSettle();

      expect(
        router.router.stack.last,
        isA<AnswerQuestionRoute>().having(
          (route) => (route.profileId, route.question.itemKey),
          'profile and item',
          ('profile-1', 'q_00000002'),
        ),
      );
    });
  });
}
