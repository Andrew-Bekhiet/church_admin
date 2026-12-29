import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/church_admin.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_core_server.dart';
import '../support/own_rule_server.dart';

void main() {
  // Tuesday noon in Cairo.
  final noon = DateTime.utc(2026, 12, 22, 10);
  const newItem = NewCustomItem(
    title: 'مكالمة',
    type: CoreItemType.check,
    target: 1,
  );
  const alms = NewCustomItem(
    title: 'صدقة',
    type: CoreItemType.check,
    target: 1,
  );
  const question = RuleQuestion(
    text: 'اتعلمت إيه؟',
    answerKind: AnswerKind.text,
    visibility: AnswerVisibility.shared,
    countsInPoints: true,
  );
  const privateQuestion = {
    'text': 'اتعلمت إيه؟',
    'answer_kind': 'text',
    'visibility': 'private',
    'counts_in_points': false,
  };

  FakeCoreReply withVisit() =>
      OwnRuleReplies.ownRule((_) => [OwnRuleReplies.visit()]);
  FakeCoreReply withReading() => OwnRuleReplies.ownRule(
    (_) => [OwnRuleReplies.free('c_11111111', 'قراءة')],
  );

  late OwnRuleServer server;

  setUp(() {
    server = OwnRuleServer()
      ..reply(OwnRuleReplies.ownRulePath, [withVisit()])
      ..reply(OwnRuleReplies.rulePath, [OwnRuleReplies.rule()]);
  });

  OwnRuleCubit newCubit() => OwnRuleCubit(
    profileId: OwnRuleReplies.profileId,
    notebookApi: CoreNotebookApi(http: server.httpClient),
  );

  Future<T> atNoon<T>(Future<T> Function() body, [DateTime? now]) =>
      withClock(Clock.fixed(now ?? noon), body);

  Future<void> addAndSave(OwnRuleCubit cubit) => atNoon(() async {
    await cubit.load();
    cubit.addItem(newItem);
    await cubit.save();
  });

  OwnRuleEditing editing(OwnRuleCubit cubit) => cubit.state as OwnRuleEditing;

  void removeAdded(OwnRuleCubit cubit) => cubit.editItem(
    RemoveRuleItem(editing(cubit).draft.items.last.onFirstDay),
  );

  List<String> titlesOf(OwnRuleCubit cubit) => [
    for (final item in editing(cubit).draft.items) item.onFirstDay.name,
  ];

  List<Json> puts() => [
    for (final request in server.requestsTo(OwnRuleReplies.ownRulePath))
      if (request.method == 'PUT') request.data as Json,
  ];

  List<Json> itemsOn(Json body, int weekday) => [
    for (final item
        in ((body['weekdays'] as List<Object?>)[weekday]! as Json)['items']
            as List<Object?>)
      item! as Json,
  ];

  List<String> keysOn(Json body, int weekday) => [
    for (final item in itemsOn(body, weekday)) item['key']! as String,
  ];

  group('OwnRuleCubit', () {
    late Completer<FakeCoreReply> answer;

    blocTest<OwnRuleCubit, OwnRuleState>(
      'what his rule took is left out on those days alone',
      setUp: () => server.reply(OwnRuleReplies.rulePath, [
        OwnRuleReplies.rule(
          (day) => [
            if (day == 0)
              OwnRuleReplies.free(
                'c_0a1b2c3d',
                'زيارة مريض',
                source: 'cohort',
              ),
          ],
        ),
      ]),
      build: newCubit,
      act: addAndSave,
      verify: (cubit) {
        expect(keysOn(puts().single, 0), isNot(contains('c_0a1b2c3d')));
        for (var day = 1; day < 7; day++) {
          expect(keysOn(puts().single, day), contains('c_0a1b2c3d'));
        }
        expect((cubit.state as OwnRuleSaved).leftOut, ['زيارة مريض']);
      },
    );

    blocTest<OwnRuleCubit, OwnRuleState>(
      'his own item in his rule is not left out',
      setUp: () => server.reply(OwnRuleReplies.rulePath, [
        OwnRuleReplies.rule((_) => [OwnRuleReplies.visit()]),
      ]),
      build: newCubit,
      act: addAndSave,
      verify: (cubit) {
        expect(keysOn(puts().single, 2), contains('c_0a1b2c3d'));
        expect((cubit.state as OwnRuleSaved).leftOut, isEmpty);
      },
    );

    Json comingFrom(String day) => {
      'source': 'personal',
      'set_by_kind': 'servant',
      'effective_date': day,
      'weekdays': OwnRuleReplies.week(
        (_) => [
          OwnRuleReplies.free('c_0a1b2c3d', 'زيارة', source: 'personal'),
        ],
      ),
      'offered_items': <Json>[],
    };

    blocTest<OwnRuleCubit, OwnRuleState>(
      'a coming rule that has started is the one compared',
      setUp: () => server.reply(OwnRuleReplies.rulePath, [
        OwnRuleReplies.rule(null, comingFrom('2026-12-22')),
      ]),
      build: newCubit,
      act: addAndSave,
      verify: (_) => expect(
        keysOn(puts().single, 3),
        isNot(contains('c_0a1b2c3d')),
      ),
    );

    blocTest<OwnRuleCubit, OwnRuleState>(
      "beside a coming rule, what a class's rule holds now is still left out",
      setUp: () {
        server
          ..reply(OwnRuleReplies.rulePath, [
            OwnRuleReplies.rule(
              (_) => [
                OwnRuleReplies.free('c_55555555', 'خدمة', source: 'cohort'),
              ],
              comingFrom('2026-12-22'),
            ),
          ])
          ..reply(OwnRuleReplies.ownRulePath, [
            OwnRuleReplies.ownRule(
              (_) => [OwnRuleReplies.free('c_55555555', 'خدمة')],
            ),
          ]);
      },
      build: newCubit,
      act: addAndSave,
      verify: (_) =>
          expect(keysOn(puts().single, 3), isNot(contains('c_55555555'))),
    );

    blocTest<OwnRuleCubit, OwnRuleState>(
      'nothing is sent while his rule cannot be read',
      setUp: () => server.reply(OwnRuleReplies.rulePath, [
        OwnRuleReplies.rule(),
        const FakeCoreReply.offline(),
      ]),
      build: newCubit,
      act: addAndSave,
      verify: (cubit) {
        expect(puts(), isEmpty);
        expect(cubit.state, isA<OwnRuleNotChecked>());
        expect(editing(cubit).draft.items, hasLength(2));
      },
    );

    Json ownQuestion(String text) => {
      'key': 'q_44444444',
      'type': 'check',
      'target': 1,
      'title': text,
      'question': {...privateQuestion, 'text': text},
      'source': {'kind': 'own'},
    };

    late int readsOfHisItems;

    blocTest<OwnRuleCubit, OwnRuleState>(
      'his items are asked for before his rule has answered a save',
      setUp: () {
        answer = Completer();
        server.reply(OwnRuleReplies.rulePath, [
          OwnRuleReplies.rule(),
          answer.future,
        ]);
      },
      build: newCubit,
      act: (cubit) => atNoon(() async {
        await cubit.load();
        final save = cubit.save();
        await pumpEventQueue();
        readsOfHisItems = server.requestsTo(OwnRuleReplies.ownRulePath).length;
        answer.complete(OwnRuleReplies.rule());
        await save;
      }),
      verify: (_) => expect(readsOfHisItems, 2),
    );

    late OwnItemAddResult added;
  });
}
