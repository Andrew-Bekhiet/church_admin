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
  });
}
