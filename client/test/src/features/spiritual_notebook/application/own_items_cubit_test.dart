import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/own_items_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/own_items_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_notebook_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/own_items.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/rule_item_in_words.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_core_server.dart';
import '../support/own_rule_server.dart';

void main() {
  FakeCoreReply withVisit() =>
      OwnRuleReplies.ownRule((_) => [OwnRuleReplies.visit()]);
  FakeCoreReply withReading() => OwnRuleReplies.ownRule(
    (_) => [OwnRuleReplies.free('c_11111111', 'قراءة')],
  );
  OwnItems savedReading() => OwnItems.fromJson({
    'available': true,
    'weekdays': OwnRuleReplies.week(
      (_) => [OwnRuleReplies.free('c_11111111', 'قراءة')],
    ),
  });

  late OwnRuleServer server;
  late Completer<FakeCoreReply> answer;

  setUp(() {
    server = OwnRuleServer()..reply(OwnRuleReplies.ownRulePath, [withVisit()]);
  });

  OwnItemsCubit newCubit() => OwnItemsCubit(
    profileId: OwnRuleReplies.profileId,
    notebookApi: CoreNotebookApi(http: server.httpClient),
  );

  List<String> titlesOf(OwnItemsCubit cubit) => [
    for (final item in (cubit.state as OwnItemsLoaded).savedWeek.items)
      item.onFirstDay.nameIn(t),
  ];

  group('OwnItemsCubit', () {
    blocTest<OwnItemsCubit, OwnItemsState>(
      'items that are not offered to him are hidden',
      setUp: () => server.reply(OwnRuleReplies.ownRulePath, [
        OwnRuleReplies.ownRule((_) => [], available: false),
      ]),
      build: newCubit,
      act: (cubit) => cubit.load(),
      expect: () => [const OwnItemsHidden()],
    );

    blocTest<OwnItemsCubit, OwnItemsState>(
      'a feature switched off for him is hidden',
      setUp: () => server.reply(OwnRuleReplies.ownRulePath, [
        FakeCoreReply.error(403, 'feature_disabled'),
      ]),
      build: newCubit,
      act: (cubit) => cubit.load(),
      expect: () => [const OwnItemsHidden()],
    );

    blocTest<OwnItemsCubit, OwnItemsState>(
      'a reload that fails keeps what is shown',
      setUp: () => server.reply(OwnRuleReplies.ownRulePath, [
        withVisit(),
        const FakeCoreReply.offline(),
      ]),
      build: newCubit,
      act: (cubit) async {
        await cubit.load();
        await cubit.load();
      },
      expect: () => [isA<OwnItemsLoaded>()],
    );

    blocTest<OwnItemsCubit, OwnItemsState>(
      'a reading that is answered late does not undo a later one',
      setUp: () {
        answer = Completer();
        server.reply(OwnRuleReplies.ownRulePath, [
          answer.future,
          withReading(),
        ]);
      },
      build: newCubit,
      act: (cubit) async {
        final first = cubit.load();
        await pumpEventQueue();
        await cubit.load();
        answer.complete(withVisit());
        await first;
      },
      verify: (cubit) => expect(titlesOf(cubit), ['قراءة']),
    );

    blocTest<OwnItemsCubit, OwnItemsState>(
      'the items an editor saved are shown though reading them fails',
      setUp: () => server.reply(OwnRuleReplies.ownRulePath, [
        withVisit(),
        const FakeCoreReply.offline(),
      ]),
      build: newCubit,
      act: (cubit) async {
        await cubit.load();
        cubit.show(savedReading());
        await cubit.load();
      },
      verify: (cubit) => expect(titlesOf(cubit), ['قراءة']),
    );

    blocTest<OwnItemsCubit, OwnItemsState>(
      'items saved after it closed are dropped',
      build: newCubit,
      act: (cubit) async {
        await cubit.load();
        await cubit.close();
        cubit.show(savedReading());
      },
      verify: (cubit) => expect(titlesOf(cubit), ['زيارة مريض']),
    );
  });
}
