import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_member_rule_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_member_rule_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_group_rules_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_supervision_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_visibility.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_servant_permission.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_user_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/new_rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item_edit.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_question.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/standing_questions_changes.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../fakes/fake_feature_flags_repo.dart';
import '../support/fake_core_server.dart';

class MockCoreGroupRulesApi extends Mock implements CoreGroupRulesApi {}

void main() {
  const private = RuleQuestion(
    text: 'موقف حسّيت فيه بربنا؟',
    answerKind: AnswerKind.text,
    visibility: AnswerVisibility.private,
    countsInPoints: true,
  );

  const item = RuleItem(
    key: 'q_0a1b2c3d',
    type: CoreItemType.check,
    target: 1,
    core: false,
    title: 'موقف حسّيت فيه بربنا؟',
    question: private,
  );

  late FakeCoreServer server;

  setUp(() => server = FakeCoreServer());

  Future<T> onTheDay<T>(Future<T> Function() body) =>
      withClock(Clock.fixed(DateTime.utc(2026, 12, 26, 10)), body);

  ServantMemberRuleCubit build() {
    server.reply('/v1/people/person-1/rule', const [
      FakeCoreReply(200, {
        'source': 'personal',
        'weekdays': [
          {
            'weekday': 0,
            'items': [
              {
                'key': 'q_0a1b2c3d',
                'title': 'موقف حسّيت فيه بربنا؟',
                'question': {
                  'text': 'موقف حسّيت فيه بربنا؟',
                  'answer_kind': 'text',
                  'visibility': 'shared',
                  'counts_in_points': true,
                },
                'source': {'kind': 'personal'},
              },
            ],
          },
        ],
      }),
    ]);

    return ServantMemberRuleCubit(
      personRef: 'person-1',
      cohort: const CoreCohort(
        id: 'cohort-1',
        ref: 'cls:class-1',
        name: 'فصل رابعة',
        kind: CoreCohortKind.classCohort,
        deleted: false,
      ),
      supervisionApi: CoreSupervisionApi(http: server.httpClient),
      groupRulesApi: MockCoreGroupRulesApi(),
      role: const CoreUserRole(
        isPriest: false,
        churchWide: {},
        byCohortRef: {
          'cls:class-1': {CoreServantPermission.setRule},
        },
      ),
      featureFlags: FakeFeatureFlagsRepo(
        enableSpiritualNotebookSupervision: true,
      ),
    );
  }

  blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
    'a question is added on the days it was written for',
    build: build,
    act: (cubit) => onTheDay(() async {
      await cubit.loadRule();
      cubit.addItem(
        const NewQuestionItem(
          private,
          days: {CoreWeekday.sunday, CoreWeekday.wednesday},
        ),
      );
    }),
    verify: (cubit) {
      final added = (cubit.state as ServantMemberRuleLoaded).draft.items
          .singleWhere((grouped) => grouped.key != 'q_0a1b2c3d');
      expect(added.days, {CoreWeekday.sunday, CoreWeekday.wednesday});
      expect(added.onFirstDay.question, private);
      expect(added.onFirstDay.isStandingQuestion, isFalse);
    },
  );

  blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
    'an edit and two written questions from the standing ones arrive in one '
    'state, each with its own key',
    build: build,
    act: (cubit) => onTheDay(() async {
      await cubit.loadRule();
      cubit.takeQuestions(
        const StandingQuestionsChanges(
          edits: [RemoveRuleItem(item)],
          written: [
            NewQuestionItem(private, days: {CoreWeekday.monday}),
            NewQuestionItem(
              private,
              days: {CoreWeekday.tuesday, CoreWeekday.wednesday},
            ),
          ],
        ),
      );
    }),
    expect: () => [
      isA<ServantMemberRuleLoading>(),
      isA<ServantMemberRuleLoaded>(),
      isA<ServantMemberRuleLoaded>()
          .having(
            (state) => state.draft.items.map((grouped) => grouped.days),
            'days',
            [
              {CoreWeekday.monday},
              {CoreWeekday.tuesday, CoreWeekday.wednesday},
            ],
          )
          .having(
            (state) => {
              for (final grouped in state.draft.items) grouped.key,
            }.difference({item.key}),
            'keys',
            hasLength(2),
          ),
    ],
  );
}
