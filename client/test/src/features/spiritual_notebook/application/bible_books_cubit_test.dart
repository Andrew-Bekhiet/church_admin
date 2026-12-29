import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/bible_books_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/bible_books_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_group_rules_api.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_core_server.dart';

void main() {
  const booksPath = '/v1/bible/books';
  const noBooks = FakeCoreReply(200, {'items': <Object>[]});

  late FakeCoreServer server;
  late Completer<FakeCoreReply> answer;

  setUp(() => server = FakeCoreServer());

  BibleBooksCubit newCubit() =>
      BibleBooksCubit(api: CoreGroupRulesApi(http: server.httpClient));

  group('BibleBooksCubit', () {
    blocTest<BibleBooksCubit, BibleBooksState>(
      'books that could not be read can be asked for again',
      setUp: () => server.reply(booksPath, [
        const FakeCoreReply.offline(),
        noBooks,
      ]),
      build: newCubit,
      act: (cubit) async {
        await cubit.load();
        await cubit.load();
      },
      expect: () => [
        isA<BibleBooksLoading>(),
        isA<BibleBooksFailed>(),
        isA<BibleBooksLoading>(),
        isA<BibleBooksLoaded>(),
      ],
    );

    blocTest<BibleBooksCubit, BibleBooksState>(
      'books being read are not asked for twice',
      setUp: () {
        answer = Completer();
        server.reply(booksPath, [answer.future]);
      },
      build: newCubit,
      act: (cubit) async {
        final first = cubit.load();
        await cubit.load();
        answer.complete(noBooks);
        await first;
      },
      verify: (_) => expect(server.requestsTo(booksPath), hasLength(1)),
    );

    blocTest<BibleBooksCubit, BibleBooksState>(
      'books that arrive after it closed are dropped',
      setUp: () {
        answer = Completer();
        server.reply(booksPath, [answer.future]);
      },
      build: newCubit,
      act: (cubit) async {
        final books = cubit.load();
        await pumpEventQueue();
        await cubit.close();
        answer.complete(noBooks);
        await books;
      },
      verify: (cubit) => expect(cubit.state, isA<BibleBooksLoading>()),
    );
  });
}
