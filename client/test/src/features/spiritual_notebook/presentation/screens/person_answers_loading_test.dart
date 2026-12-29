import 'dart:async';

import 'package:church_admin/src/features/spiritual_notebook/application/person_answers_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_questions_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/resolved_person_info.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/person_answers_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/core_status_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fake_core_server.dart';
import '../../support/pump_spiritual_notebook.dart';

/// The retry and the next page of a member's answers, while the Core has not
/// answered.
void main() {
  const path = '/v1/people/person-1/answers';
  const person = ResolvedPersonInfo(
    personRef: 'person-1',
    displayName: 'ماركو سمير',
  );
  const firstPage = FakeCoreReply(200, {
    'items': [
      {'day': '2026-12-21', 'question_text': 'اتعلمت إيه؟', 'shared': true},
    ],
    'next_cursor': 'two',
  });

  late FakeCoreServer server;
  late PersonAnswersCubit answers;

  setUpAll(() => initializeDateFormatting('ar_EG'));

  setUp(() {
    server = FakeCoreServer();
    answers = PersonAnswersCubit(
      personRef: 'person-1',
      questionsApi: CoreQuestionsApi(http: server.httpClient),
    );
  });
  tearDown(() => answers.close());

  Future<void> open(WidgetTester tester) async {
    await SpiritualNotebookTestApp.pump(
      tester,
      PersonAnswersScreen(person: person, answers: answers),
    );
    await tester.pumpAndSettle();
  }

  Future<void> pressTwice(WidgetTester tester, Key key) async {
    await tester.tap(find.byKey(key));
    await tester.pump();
    await tester.tap(find.byKey(key), warnIfMissed: false);
    await tester.pump();
  }

  for (final succeeds in [true, false]) {
    final end = succeeds ? 'the Core answers' : 'the Core fails';

    testWidgets('the retry turns and asks once until $end', (tester) async {
      final answer = Completer<FakeCoreReply>();
      server.reply(path, [const FakeCoreReply.offline(), answer.future]);
      await open(tester);
      final spinner = find.byKey(CoreStatusViewKeys.actionProgress);

      await pressTwice(tester, CoreStatusViewKeys.action);

      expect(spinner, findsOneWidget);

      answer.complete(
        succeeds
            ? const FakeCoreReply(200, {'items': <Object>[]})
            : const FakeCoreReply.offline(),
      );
      await tester.pumpAndSettle();

      expect(spinner, findsNothing);
      expect(server.requestsTo(path), hasLength(2));
    });

    testWidgets('«المزيد» turns and asks once until $end', (tester) async {
      final answer = Completer<FakeCoreReply>();
      server.reply(path, [firstPage, answer.future]);
      await open(tester);
      final spinner = find.byKey(PersonAnswersScreenKeys.moreProgress);

      await pressTwice(tester, PersonAnswersScreenKeys.more);

      expect(spinner, findsOneWidget);

      answer.complete(
        succeeds
            ? const FakeCoreReply(200, {'items': <Object>[]})
            : const FakeCoreReply.offline(),
      );
      await tester.pumpAndSettle();

      expect(spinner, findsNothing);
      expect(server.requestsTo(path), hasLength(2));
    });
  }
}
