import 'dart:async';

import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_questions_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_visibility.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/own_answer.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/own_answers_page.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/own_answers_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/own_answers_read_notice.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../utils.dart';
import '../../support/pump_spiritual_notebook.dart';
import '../../support/servant_notebook_cubit_fixture.dart';

class MockCoreQuestionsApi extends Mock implements CoreQuestionsApi {}

void main() {
  const verse = OwnAnswer(
    day: '2026-12-20',
    itemKey: 'q_00000001',
    questionText: 'إيه أكتر آية أثّرت فيك النهارده؟',
    text: 'طمأنتني',
    visibility: AnswerVisibility.private,
  );

  late MockCoreQuestionsApi api;

  setUp(() {
    api = MockCoreQuestionsApi();
    initGlobalProviderContainer([
      coreQuestionsApiProvider.overrideWithValue(api),
      coreNotebookApiProvider.overrideWithValue(MockCoreNotebookApi()),
    ]);
  });
  tearDown(defaultTearDown);

  Future<void> pumpScreen(
    WidgetTester tester,
  ) async {
    await SpiritualNotebookTestApp.pump(
      tester,
      OwnAnswersScreen(
        profileId: 'profile-1',
        onOpenQuestion: (_) async {},
      ),
      disableAnimations: true,
    );
    await tester.pumpAndSettle();
  }

  for (final succeeds in [true, false]) {
    final end = succeeds ? 'the Core answers' : 'the Core fails';

    testWidgets('the retry of a later page turns and asks once until $end', (
      tester,
    ) async {
      final answer = Completer<OwnAnswersPage>();
      when(() => api.getOwnAnswers('profile-1')).thenAnswer(
        (_) async => const OwnAnswersPage(items: [verse], nextCursor: 'two'),
      );
      when(() => api.getOwnAnswers('profile-1', cursor: 'two')).thenAnswer(
        (_) async => throw const CoreNetworkException(message: 'offline'),
      );
      await pumpScreen(tester);
      when(
        () => api.getOwnAnswers('profile-1', cursor: 'two'),
      ).thenAnswer((_) => answer.future);
      final retry = find.byKey(OwnAnswersReadNoticeKeys.retry);
      final spinner = find.byKey(OwnAnswersReadNoticeKeys.retryProgress);

      await tester.tap(retry);
      await tester.pump();
      await tester.tap(retry, warnIfMissed: false);
      await tester.pump();

      expect(spinner, findsOneWidget);

      if (succeeds) {
        answer.complete(const OwnAnswersPage(items: []));
      } else {
        answer.completeError(const CoreNetworkException(message: 'offline'));
      }
      await tester.pumpAndSettle();

      expect(spinner, findsNothing);
      verify(
        () => api.getOwnAnswers('profile-1', cursor: 'two'),
      ).called(2);
    });
  }
}
