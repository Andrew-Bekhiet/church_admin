import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/own_rule_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/own_rule_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_notebook_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_visibility.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/new_rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item_edit.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_question.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/rule_item_in_words.dart';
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

  List<String> titlesOf(OwnRuleCubit cubit) => [
    for (final item in editing(cubit).draft.items) item.onFirstDay.nameIn(t),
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
            for (final item in state.draft.items) item.onFirstDay.nameIn(t),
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
  });
}
