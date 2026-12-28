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
    blocTest<OwnRuleCubit, OwnRuleState>(
      'items that are not offered to him are hidden',
      setUp: () => server.reply(OwnRuleReplies.ownRulePath, [
        OwnRuleReplies.ownRule((_) => [], available: false),
      ]),
      build: newCubit,
      act: (cubit) => atNoon(cubit.load),
      expect: () => [const OwnRuleHidden()],
    );

    blocTest<OwnRuleCubit, OwnRuleState>(
      'a feature switched off for him is hidden',
      setUp: () => server.reply(OwnRuleReplies.ownRulePath, [
        FakeCoreReply.error(403, 'feature_disabled'),
      ]),
      build: newCubit,
      act: (cubit) => atNoon(cubit.load),
      expect: () => [const OwnRuleHidden()],
    );

    blocTest<OwnRuleCubit, OwnRuleState>(
      'an editor that cannot read his rule offers a retry',
      setUp: () => server.reply(OwnRuleReplies.rulePath, [
        const FakeCoreReply.offline(),
      ]),
      build: newCubit,
      act: (cubit) => atNoon(cubit.load),
      expect: () => [isA<OwnRuleLoadFailed>()],
    );

    late Completer<FakeCoreReply> answer;

    blocTest<OwnRuleCubit, OwnRuleState>(
      'a program item his rule always has is not offered to him',
      setUp: () {
        server
          ..reply(OwnRuleReplies.ownRulePath, [
            OwnRuleReplies.ownRule(
              (_) => [],
              offered: [
                OwnRuleReplies.free('bible', 'إنجيل', source: 'program'),
                OwnRuleReplies.free('agpeya', 'أجبية', source: 'program'),
              ],
            ),
          ])
          ..reply(OwnRuleReplies.rulePath, [
            OwnRuleReplies.rule(
              (_) => [
                OwnRuleReplies.free('bible', 'إنجيل', source: 'program'),
              ],
            ),
          ]);
      },
      build: newCubit,
      act: (cubit) => atNoon(cubit.load),
      verify: (cubit) => expect(
        [for (final item in editing(cubit).programItemsToAdd) item.key],
        ['agpeya'],
      ),
    );

    blocTest<OwnRuleCubit, OwnRuleState>(
      'a program item is added on the days his rule lacks it',
      setUp: () => server.reply(OwnRuleReplies.rulePath, [
        OwnRuleReplies.rule(
          (day) => [
            if (day == 0)
              OwnRuleReplies.free('bible', 'إنجيل', source: 'program'),
          ],
        ),
      ]),
      build: newCubit,
      act: (cubit) => atNoon(() async {
        await cubit.load();
        cubit.addItem(
          const NewProgramItem(
            RuleItem(
              key: 'bible',
              type: CoreItemType.check,
              target: 1,
              core: false,
            ),
          ),
        );
      }),
      verify: (cubit) => expect(
        editing(cubit).draft.itemWith('bible')?.days,
        {
          CoreWeekday.monday,
          CoreWeekday.tuesday,
          CoreWeekday.wednesday,
          CoreWeekday.thursday,
          CoreWeekday.friday,
          CoreWeekday.saturday,
        },
      ),
    );

    blocTest<OwnRuleCubit, OwnRuleState>(
      'a save sends all seven days from today',
      build: newCubit,
      act: addAndSave,
      verify: (cubit) {
        expect(puts().single['effective_date'], '2026-12-22');
        expect(puts().single['weekdays'], hasLength(7));
        expect(keysOn(puts().single, 5).first, 'c_0a1b2c3d');
        expect(keysOn(puts().single, 5), hasLength(2));
        expect(cubit.state, isA<OwnRuleSaved>());
        expect(editing(cubit).hasUnsavedChanges, isFalse);
      },
    );

    blocTest<OwnRuleCubit, OwnRuleState>(
      'an untouched item goes back as it was read',
      setUp: () => server.reply(OwnRuleReplies.ownRulePath, [
        OwnRuleReplies.ownRule(
          (_) => [
            {
              ...OwnRuleReplies.free('c_22222222', 'سجدات'),
              'type': 'count',
              'target': 12,
            },
            {
              'key': 'r_33333333',
              'type': 'count',
              'target': 2,
              'reading': {
                'book': 'ACT',
                'from_chapter': 1,
                'to_chapter': 28,
                'start_date': '2026-12-01',
              },
              'source': {'kind': 'own'},
            },
            {
              'key': 'q_44444444',
              'type': 'check',
              'target': 1,
              'title': 'اتعلمت إيه؟',
              'question': privateQuestion,
              'source': {'kind': 'own'},
            },
          ],
        ),
      ]),
      build: newCubit,
      act: addAndSave,
      verify: (_) => expect(itemsOn(puts().single, 0).take(3), [
        {
          'key': 'c_22222222',
          'target': 12,
          'custom': {'title': 'سجدات', 'type': 'count'},
        },
        {
          'key': 'r_33333333',
          'target': 2,
          'reading': {
            'book': 'ACT',
            'from_chapter': 1,
            'to_chapter': 28,
            'start_date': '2026-12-01',
          },
        },
        {'key': 'q_44444444', 'target': 1, 'question': privateQuestion},
      ]),
    );

    blocTest<OwnRuleCubit, OwnRuleState>(
      'new days and a new target of a saved item are sent',
      build: newCubit,
      act: (cubit) => atNoon(() async {
        await cubit.load();
        cubit.editItem(
          SetRuleItem(
            editing(cubit).savedWeek.items.single.onFirstDay,
            const {CoreWeekday.monday},
            target: 4,
          ),
        );
        await cubit.save();
      }),
      verify: (_) {
        expect(keysOn(puts().single, 0), isEmpty);
        expect(itemsOn(puts().single, 1).single['target'], 4);
      },
    );

    blocTest<OwnRuleCubit, OwnRuleState>(
      'a removed item is not sent',
      build: newCubit,
      act: (cubit) => atNoon(() async {
        await cubit.load();
        cubit.editItem(
          RemoveRuleItem(editing(cubit).savedWeek.items.single.onFirstDay),
        );
        await cubit.save();
      }),
      verify: (_) {
        for (var day = 0; day < 7; day++) {
          expect(keysOn(puts().single, day), isEmpty);
        }
      },
    );

    blocTest<OwnRuleCubit, OwnRuleState>(
      'an edited question of his own stays private and uncounted',
      build: newCubit,
      act: (cubit) => atNoon(() async {
        await cubit.load();
        cubit.addItem(
          const NewQuestionItem(question, days: {CoreWeekday.sunday}),
        );
        cubit.editItem(
          SetRuleQuestion(
            editing(cubit).draft.items.last.onFirstDay,
            question,
            const {CoreWeekday.monday},
          ),
        );
        await cubit.save();
      }),
      verify: (_) =>
          expect(itemsOn(puts().single, 1).last['question'], privateQuestion),
    );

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

    blocTest<OwnRuleCubit, OwnRuleState>(
      'nothing is sent while his items cannot be read again',
      setUp: () => server.reply(OwnRuleReplies.ownRulePath, [
        withVisit(),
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

    blocTest<OwnRuleCubit, OwnRuleState>(
      'items changed elsewhere are not written over until he saves again',
      setUp: () => server.reply(OwnRuleReplies.ownRulePath, [
        withVisit(),
        withReading(),
      ]),
      build: newCubit,
      act: addAndSave,
      verify: (cubit) {
        expect(puts(), isEmpty);
        expect(cubit.state, isA<OwnRuleChangedElsewhere>());
        expect(titlesOf(cubit), ['قراءة', 'مكالمة']);
      },
    );

    blocTest<OwnRuleCubit, OwnRuleState>(
      'a second save after that sends his edits over what is there',
      setUp: () => server.reply(OwnRuleReplies.ownRulePath, [
        withVisit(),
        withReading(),
      ]),
      build: newCubit,
      act: (cubit) async {
        await addAndSave(cubit);
        await atNoon(cubit.save);
      },
      verify: (cubit) {
        expect(keysOn(puts().single, 0).first, 'c_11111111');
        expect(cubit.state, isA<OwnRuleSaved>());
      },
    );

    blocTest<OwnRuleCubit, OwnRuleState>(
      'items withdrawn from him before a save are said so and kept',
      setUp: () => server.reply(OwnRuleReplies.ownRulePath, [
        withVisit(),
        OwnRuleReplies.ownRule((_) => [], available: false),
      ]),
      build: newCubit,
      act: addAndSave,
      verify: (cubit) {
        expect(puts(), isEmpty);
        expect(cubit.state, isA<OwnRuleSaveWithdrawn>());
        expect(editing(cubit).draft.items, hasLength(2));
      },
    );

    blocTest<OwnRuleCubit, OwnRuleState>(
      'an answer from another day is not taken as saved',
      setUp: () => server.saves.add(withVisit()),
      build: newCubit,
      act: addAndSave,
      verify: (cubit) {
        expect(cubit.state, isA<OwnRuleSaveUnconfirmed>());
        expect(titlesOf(cubit), ['زيارة مريض', 'مكالمة']);
        expect(editing(cubit).canSave, isTrue);
      },
    );

    blocTest<OwnRuleCubit, OwnRuleState>(
      'an answer without the added item is not taken as saved',
      setUp: () => server.saves.add(
        OwnRuleReplies.ownRule(
          (_) => [OwnRuleReplies.visit()],
          effectiveDate: '2026-12-22',
        ),
      ),
      build: newCubit,
      act: addAndSave,
      verify: (cubit) {
        expect(cubit.state, isA<OwnRuleSaveUnconfirmed>());
        expect(titlesOf(cubit), ['زيارة مريض', 'مكالمة']);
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

    blocTest<OwnRuleCubit, OwnRuleState>(
      'an answer with the old text of a question he changed is not taken as '
      'saved',
      setUp: () {
        server
          ..reply(OwnRuleReplies.ownRulePath, [
            OwnRuleReplies.ownRule((_) => [ownQuestion('اتعلمت إيه؟')]),
          ])
          ..saves.add(
            OwnRuleReplies.ownRule(
              (_) => [ownQuestion('اتعلمت إيه؟')],
              effectiveDate: '2026-12-22',
            ),
          );
      },
      build: newCubit,
      act: (cubit) => atNoon(() async {
        await cubit.load();
        cubit.editItem(
          SetRuleQuestion(
            editing(cubit).savedWeek.items.single.onFirstDay,
            question.copyWith(text: 'شكرت على إيه؟'),
            const {
              CoreWeekday.sunday,
              CoreWeekday.monday,
              CoreWeekday.tuesday,
              CoreWeekday.wednesday,
              CoreWeekday.thursday,
              CoreWeekday.friday,
              CoreWeekday.saturday,
            },
          ),
        );
        await cubit.save();
      }),
      verify: (cubit) {
        expect(cubit.state, isA<OwnRuleSaveUnconfirmed>());
        expect(titlesOf(cubit), ['شكرت على إيه؟']);
        expect(editing(cubit).hasUnsavedChanges, isTrue);
      },
    );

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

    blocTest<OwnRuleCubit, OwnRuleState>(
      'a save after a lost answer keeps its op id',
      setUp: () => server.saves.add(const FakeCoreReply.offline()),
      build: newCubit,
      act: (cubit) async {
        await addAndSave(cubit);
        await atNoon(cubit.save);
      },
      verify: (_) {
        expect(puts(), hasLength(2));
        expect(puts().last['op_id'], puts().first['op_id']);
      },
    );

    blocTest<OwnRuleCubit, OwnRuleState>(
      'a change taken back after a lost answer can still be sent',
      setUp: () => server.savesKeptUnanswered = 1,
      build: newCubit,
      act: (cubit) async {
        await addAndSave(cubit);
        removeAdded(cubit);
        await atNoon(cubit.save);
      },
      expect: () => contains(
        isA<OwnRuleEditing>().having(
          (state) => (state.draft == state.savedWeek, state.hasUnsavedChanges),
          'taken back and still to be sent',
          (true, true),
        ),
      ),
      verify: (cubit) {
        expect(puts(), hasLength(2));
        expect(keysOn(puts().last, 0), ['c_0a1b2c3d']);
        expect(cubit.state, isA<OwnRuleSaved>());
        expect(editing(cubit).hasUnsavedChanges, isFalse);
      },
    );

    blocTest<OwnRuleCubit, OwnRuleState>(
      'an item found kept is still to be removed after the save is refused',
      setUp: () {
        server
          ..savesKeptUnanswered = 1
          ..saves.add(FakeCoreReply.error(429, 'rate_limited'));
      },
      build: newCubit,
      act: (cubit) async {
        await addAndSave(cubit);
        await atNoon(cubit.save);
        removeAdded(cubit);
      },
      verify: (cubit) {
        expect(puts(), hasLength(2));
        expect(editing(cubit).hasUnsavedChanges, isTrue);
        expect(editing(cubit).canSave, isTrue);
      },
    );

    blocTest<OwnRuleCubit, OwnRuleState>(
      'his kept write is not called a change from elsewhere after another '
      'answer is lost',
      setUp: () {
        server
          ..savesKeptUnanswered = 1
          ..saves.add(const FakeCoreReply.offline());
      },
      build: newCubit,
      act: (cubit) async {
        await addAndSave(cubit);
        cubit.addItem(alms);
        await atNoon(cubit.save);
        await atNoon(cubit.save);
      },
      verify: (cubit) {
        expect(puts(), hasLength(3));
        expect(cubit.state, isA<OwnRuleSaved>());
      },
    );

    blocTest<OwnRuleCubit, OwnRuleState>(
      'a change taken back after a server error is still to be sent',
      setUp: () => server.saves.add(FakeCoreReply.error(500, 'internal')),
      build: newCubit,
      act: (cubit) async {
        await addAndSave(cubit);
        removeAdded(cubit);
      },
      verify: (cubit) {
        expect(editing(cubit).hasUnsavedChanges, isTrue);
        expect(editing(cubit).canSave, isTrue);
      },
    );

    blocTest<OwnRuleCubit, OwnRuleState>(
      'a change taken back after an unconfirmed answer is still to be sent',
      setUp: () => server.saves.add(withVisit()),
      build: newCubit,
      act: (cubit) async {
        await addAndSave(cubit);
        removeAdded(cubit);
      },
      verify: (cubit) {
        expect(editing(cubit).hasUnsavedChanges, isTrue);
        expect(editing(cubit).canSave, isTrue);
      },
    );

    blocTest<OwnRuleCubit, OwnRuleState>(
      'a save closed while it reads ends without an error',
      setUp: () {
        answer = Completer();
        server.reply(OwnRuleReplies.ownRulePath, [withVisit(), answer.future]);
      },
      build: newCubit,
      act: (cubit) => atNoon(() async {
        await cubit.load();
        final save = cubit.save();
        await pumpEventQueue();
        await cubit.close();
        answer.complete(withVisit());
        await save;
      }),
      verify: (_) => expect(puts(), hasLength(1)),
    );

    blocTest<OwnRuleCubit, OwnRuleState>(
      'a save on the next day takes a new date and op id',
      setUp: () => server.saves.add(const FakeCoreReply.offline()),
      build: newCubit,
      act: (cubit) async {
        await addAndSave(cubit);
        await atNoon(cubit.save, noon.add(const Duration(days: 1)));
      },
      verify: (_) {
        expect(puts().last['effective_date'], '2026-12-23');
        expect(puts().last['op_id'], isNot(puts().first['op_id']));
      },
    );

    blocTest<OwnRuleCubit, OwnRuleState>(
      'a conflict puts his edits on what is there now',
      setUp: () {
        server.reply(OwnRuleReplies.ownRulePath, [
          withVisit(),
          withVisit(),
          withReading(),
        ]);
        server.saves.add(FakeCoreReply.error(409, 'conflict'));
      },
      build: newCubit,
      act: (cubit) async {
        await addAndSave(cubit);
        await atNoon(cubit.save);
      },
      expect: () => contains(
        isA<OwnRuleChangedElsewhere>().having(
          (state) => [
            for (final item in state.draft.items) item.onFirstDay.name,
          ],
          'his item on what is there now',
          ['قراءة', 'مكالمة'],
        ),
      ),
      verify: (_) {
        expect(puts().last['op_id'], isNot(puts().first['op_id']));
        expect(keysOn(puts().last, 0).first, 'c_11111111');
      },
    );

    blocTest<OwnRuleCubit, OwnRuleState>(
      'after a conflict it could not read, it reads before sending',
      setUp: () {
        server.reply(OwnRuleReplies.ownRulePath, [
          withVisit(),
          withVisit(),
          const FakeCoreReply.offline(),
          withReading(),
        ]);
        server.saves.add(FakeCoreReply.error(409, 'conflict'));
      },
      build: newCubit,
      act: (cubit) async {
        await addAndSave(cubit);
        cubit.addItem(alms);
        await atNoon(cubit.save);
      },
      verify: (cubit) {
        expect(puts(), hasLength(1));
        expect(titlesOf(cubit), ['قراءة', 'مكالمة', 'صدقة']);
      },
    );

    blocTest<OwnRuleCubit, OwnRuleState>(
      'a refused save keeps his edits',
      setUp: () =>
          server.saves.add(FakeCoreReply.error(422, 'validation_failed')),
      build: newCubit,
      act: addAndSave,
      verify: (cubit) {
        expect(
          (cubit.state as OwnRuleSaveFailed).error,
          isA<CoreValidationException>(),
        );
        expect(editing(cubit).draft.items, hasLength(2));
      },
    );

    late OwnItemAddResult added;

    blocTest<OwnRuleCubit, OwnRuleState>(
      'a second save and an edit wait for the answer',
      setUp: () {
        answer = Completer();
        server.saves.add(answer.future);
      },
      build: newCubit,
      act: (cubit) async {
        final first = addAndSave(cubit);
        await pumpEventQueue();
        await atNoon(cubit.save);
        added = cubit.addItem(alms);
        expect(editing(cubit).draft.items, hasLength(2));
        answer.complete(const FakeCoreReply.offline());
        await first;
      },
      verify: (cubit) {
        expect(puts(), hasLength(1));
        expect(added, isA<OwnItemNotTaken>());
        expect(titlesOf(cubit), ['زيارة مريض', 'مكالمة']);
      },
    );

    blocTest<OwnRuleCubit, OwnRuleState>(
      'an answer after it closed changes nothing',
      setUp: () {
        answer = Completer();
        server.saves.add(answer.future);
      },
      build: newCubit,
      act: (cubit) async {
        final save = addAndSave(cubit);
        await pumpEventQueue();
        await cubit.close();
        answer.complete(FakeCoreReply.error(409, 'conflict'));
        await save;
      },
      verify: (cubit) => expect(cubit.state, isA<OwnRuleSaving>()),
    );

    blocTest<OwnRuleCubit, OwnRuleState>(
      'a change that comes after it closed is dropped',
      build: newCubit,
      act: (cubit) async {
        await atNoon(cubit.load);
        await cubit.close();
        cubit
          ..addItem(newItem)
          ..editItem(
            RemoveRuleItem(RuleItem.fromJson(OwnRuleReplies.visit())),
          );
      },
      verify: (cubit) {
        expect(editing(cubit).hasUnsavedChanges, isFalse);
        expect(titlesOf(cubit), ['زيارة مريض']);
      },
    );

    blocTest<OwnRuleCubit, OwnRuleState>(
      'the item that would be the twenty-first is not added',
      setUp: () => server.reply(OwnRuleReplies.ownRulePath, [
        OwnRuleReplies.ownRule(
          (day) => [
            if (day == 5)
              for (int i = 0; i < 20; i++)
                OwnRuleReplies.free('c_000000${10 + i}', 'بند $i'),
          ],
        ),
      ]),
      build: newCubit,
      act: (cubit) => atNoon(() async {
        await cubit.load();
        added = cubit.addItem(newItem);
      }),
      verify: (cubit) {
        expect(
          added,
          isA<OwnItemDayFull>().having(
            (full) => full.weekday,
            'day',
            CoreWeekday.friday,
          ),
        );
        expect(editing(cubit).hasUnsavedChanges, isFalse);
      },
    );

    blocTest<OwnRuleCubit, OwnRuleState>(
      'his question is private and never counted',
      build: newCubit,
      act: (cubit) => atNoon(() async {
        await cubit.load();
        cubit.addItem(
          const NewQuestionItem(question, days: {CoreWeekday.sunday}),
        );
        await cubit.save();
      }),
      verify: (_) =>
          expect(itemsOn(puts().single, 0).last['question'], privateQuestion),
    );
  });
}
