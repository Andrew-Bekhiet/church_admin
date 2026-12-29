import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/rule_questions_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/rule_questions_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_questions_api.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_core_server.dart';

void main() {
  const path = '/v1/rule-questions';
  late FakeCoreServer server;
  late Completer<FakeCoreReply> late;

  setUp(() {
    server = FakeCoreServer();
    late = Completer<FakeCoreReply>();
  });

  RuleQuestionsCubit build() => RuleQuestionsCubit(
    questionsApi: CoreQuestionsApi(http: server.httpClient),
  );

  blocTest<RuleQuestionsCubit, RuleQuestionsState>(
    'a refused read ends as failed',
    setUp: () => server.reply(path, [FakeCoreReply.error(500, 'internal')]),
    build: build,
    act: (cubit) => cubit.load(),
    verify: (cubit) => expect(cubit.state, isA<RuleQuestionsLoadFailed>()),
  );

  blocTest<RuleQuestionsCubit, RuleQuestionsState>(
    'an answer that comes after the screen closed changes nothing',
    setUp: () => server.reply(path, [late.future]),
    build: build,
    act: (cubit) async {
      final read = cubit.load();
      await cubit.close();
      late.complete(
        const FakeCoreReply(200, {'items': [], 'suggestions': []}),
      );
      await read;
    },
    expect: () => [const RuleQuestionsLoading()],
  );
}
