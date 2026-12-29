import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/answer_followers_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/answer_followers_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_notebook_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_core_server.dart';

void main() {
  const followersPath = '/v1/profiles/profile-1/followers';

  late FakeCoreServer server;

  setUp(() => server = FakeCoreServer());

  AnswerFollowersCubit build() => AnswerFollowersCubit(
    profileId: 'profile-1',
    notebookApi: CoreNotebookApi(http: server.httpClient),
  );

  blocTest<AnswerFollowersCubit, AnswerFollowersState>(
    'followers that could not be read are not nobody, and say why',
    setUp: () => server.reply(followersPath, [const FakeCoreReply.offline()]),
    build: build,
    act: (cubit) => cubit.load(),
    verify: (cubit) => expect(
      cubit.state,
      isA<AnswerFollowersFailed>().having(
        (state) => state.error,
        'error',
        isA<CoreNetworkException>(),
      ),
    ),
  );

  blocTest<AnswerFollowersCubit, AnswerFollowersState>(
    'trying again shows the followers being read, then them',
    setUp: () => server.reply(followersPath, [
      const FakeCoreReply.offline(),
      const FakeCoreReply(200, {'followers': <Object>[]}),
    ]),
    build: build,
    act: (cubit) async {
      await cubit.load();
      await cubit.load();
    },
    skip: 2,
    expect: () => const [
      AnswerFollowersLoading(),
      AnswerFollowersLoaded([]),
    ],
  );
}
