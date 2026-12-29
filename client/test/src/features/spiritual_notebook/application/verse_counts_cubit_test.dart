import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/verse_counts_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/verse_counts_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_group_rules_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/book_verse_counts.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_core_server.dart';

void main() {
  const countsPath = '/v1/bible/verse-counts';
  const counted = FakeCoreReply(200, {
    'items': [
      {
        'code': 'MAT',
        'verse_counts': [25, 23],
      },
    ],
  });
  const loaded = VerseCountsLoaded([
    BookVerseCounts(code: 'MAT', verseCounts: [25, 23]),
  ]);

  late FakeCoreServer server;
  late Completer<FakeCoreReply> answer;

  setUp(() => server = FakeCoreServer());

  VerseCountsCubit newCubit() =>
      VerseCountsCubit(api: CoreGroupRulesApi(http: server.httpClient));

  group('VerseCountsCubit', () {
    blocTest<VerseCountsCubit, VerseCountsState>(
      'reads the counts',
      setUp: () => server.reply(countsPath, [counted]),
      build: newCubit,
      act: (cubit) => cubit.load(),
      verify: (cubit) => expect(cubit.state, loaded),
    );

    blocTest<VerseCountsCubit, VerseCountsState>(
      'says why the counts could not be read, and reads them on a retry',
      setUp: () => server.reply(countsPath, [
        const FakeCoreReply.offline(),
        counted,
      ]),
      build: newCubit,
      act: (cubit) async {
        await cubit.load();
        expect(cubit.state, isA<VerseCountsFailed>());
        await cubit.load();
      },
      verify: (cubit) => expect(cubit.state, loaded),
    );

    blocTest<VerseCountsCubit, VerseCountsState>(
      'a second load while one is on its way asks nothing more',
      setUp: () => server.reply(countsPath, [counted]),
      build: newCubit,
      act: (cubit) => (cubit.load(), cubit.load()).wait,
      verify: (_) => expect(server.requestsTo(countsPath), hasLength(1)),
    );

    blocTest<VerseCountsCubit, VerseCountsState>(
      'an answer after it was closed changes nothing',
      setUp: () {
        answer = Completer<FakeCoreReply>();
        server.reply(countsPath, [answer.future]);
      },
      build: newCubit,
      act: (cubit) async {
        final loading = cubit.load();
        await cubit.close();
        answer.complete(counted);
        await loading;
      },
      verify: (cubit) => expect(cubit.state, const VerseCountsLoading()),
    );
  });
}
