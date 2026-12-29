import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/own_item_add_result.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/own_rule_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/own_rule_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_notebook_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_visibility.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/new_rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item_edit.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_question.dart';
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

    late OwnItemAddResult added;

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
