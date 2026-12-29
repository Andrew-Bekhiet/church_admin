import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/services/router/app_route_url_codec.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_audience.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:church_admin/src/features/people/domain/person_edit/person_edit_intent.dart';
import 'package:church_admin/src/features/places/domain/area_edit/area_edit_intent.dart';
import 'package:church_admin/src/features/places/domain/models/area.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/person_answers_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/person_answers_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_questions_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_visibility.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_question.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_audience.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_mode.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_version.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal_collection.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/question_to_answer.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/resolved_person_info.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_question.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_week.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/seen_question.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/old_answers_notes.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../fakes/fake_feature_flags_repo.dart';
import '../../../fakes/fake_logging_service.dart';
import '../../../features/spiritual_notebook/support/fake_core_server.dart';

void main() {
  const classCohort = CoreCohort(
    id: 'cohort-1',
    ref: 'cls:class-1',
    name: 'فصل رابعة',
    kind: CoreCohortKind.classCohort,
    deleted: false,
  );

  AppRouteUrlCodec codecWith({bool isFollowUpOn = false}) => AppRouteUrlCodec(
    featureFlags: FakeFeatureFlagsRepo(
      enableSpiritualNotebookSupervision: isFollowUpOn,
    ),
    loggingService: FakeLoggingService(),
  );
  final codec = codecWith();
  final person = Person(id: 'person-id', name: 'مينا');
  const area = Area(id: 'area-id', name: 'منطقة');
  const meeting = Meeting(
    id: 'meeting-id',
    name: 'اجتماع',
    audience: MeetingAudience.personsAndServants,
    isArchived: false,
  );
  final home = AppRoute.home;

  List<AppRoute> reopen(AppRoute route, {bool isFollowUpOn = false}) =>
      codecWith(isFollowUpOn: isFollowUpOn).decode(codec.encode([route]));

  group('the address of a screen', () {
    test('is its path when the screen carries no data', () {
      expect(
        codec.encode([const SettingsRoute()]),
        Uri(path: SettingsRoute.routePath),
      );
    });

    test("carries only a record's id on the record's page", () {
      expect(
        codec.encode([ViewPersonRoute(id: person.id, person: person)]),
        Uri(
          path: ViewPersonRoute.routePath,
          queryParameters: {'id': person.id},
        ),
      );
    });

    test('carries only the id of the record being edited', () {
      expect(
        codec.encode([EditPersonRoute(intent: UpdatePerson(person: person))]),
        Uri(
          path: EditPersonRoute.routePath,
          queryParameters: {'id': person.id},
        ),
      );
    });

    test('carries no data for a blank create form', () {
      expect(
        codec.encode([const EditPersonRoute()]),
        Uri(path: EditPersonRoute.routePath),
      );
    });

    test('of the not-found page is the address that was not found', () {
      final address = Uri.parse('${ViewPersonRoute.routePath}?id=%FF');

      expect(codec.encode(codec.decode(address)), address);
    });

    test('is the top screen of the stack', () {
      expect(
        codec.encode([home, const SettingsRoute()]),
        Uri(path: SettingsRoute.routePath),
      );
    });
  });

  group('the address of a page of a member or a class', () {
    const cohort = CoreCohort(
      id: 'cohort-1',
      ref: 'cls:class-1',
      name: 'فصل رابعة',
      kind: CoreCohortKind.classCohort,
      deleted: false,
    );
    const member = ResolvedPersonInfo(
      personRef: 'person-1',
      displayName: 'ماركو مينا',
    );

    for (final (route, path, properties) in <(AppRoute, String, Json)>[
      (
        const ServantMemberRuleRoute(cohort: cohort, person: member),
        ServantMemberRuleRoute.routePath,
        {'cohort_kind': 'classCohort'},
      ),
      (
        const ServantMemberMedalsRoute(
          title: 'أوسمة ماركو',
          medals: MedalCollection(earned: [], locked: []),
        ),
        ServantMemberMedalsRoute.routePath,
        {},
      ),
      (
        const ServantLeaderboardRoute(cohort: cohort),
        ServantLeaderboardRoute.routePath,
        {'cohort_kind': 'classCohort'},
      ),
    ]) {
      test('$path names nobody, and reopens at home', () {
        expect(codec.encode([route]), Uri(path: path));
        expect(reopen(route), [home]);
        expect(route.analyticsProperties, properties);
      });
    }
  });

  group('reopening the address of', () {
    test('a screen that carries no data restores it above home', () {
      expect(reopen(const SettingsRoute()), [home, const SettingsRoute()]);
    });

    test('«الطلبات» restores it above home', () {
      expect(reopen(const ServantRequestsRoute()), [
        home,
        const ServantRequestsRoute(),
      ]);
    });

    test('«المكتبة» restores it above home', () {
      expect(reopen(const ServantLibraryRoute()), [
        home,
        const ServantLibraryRoute(),
      ]);
    });

    test("a record's page restores that page above home", () {
      expect(reopen(ViewPersonRoute(id: person.id, person: person)), [
        home,
        ViewPersonRoute(id: person.id),
      ]);
    });

    test("a meeting's page restores that page above home", () {
      expect(reopen(ViewMeetingRoute(id: meeting.id, meeting: meeting)), [
        home,
        ViewMeetingRoute(id: meeting.id),
      ]);
    });

    test('an edit screen opens the page of the record being edited', () {
      expect(reopen(const EditAreaRoute(intent: UpdateArea(area: area))), [
        home,
        ViewAreaRoute(id: area.id),
      ]);
    });

    test('a blank create form reopens a blank form', () {
      expect(reopen(const EditAreaRoute()), [home, const EditAreaRoute()]);
    });

    test("a person's analysis opens that person's page", () {
      expect(reopen(PersonAnalysisRoute(person: person)), [
        home,
        ViewPersonRoute(id: person.id),
      ]);
    });

    test('a screen whose data has no page of its own returns home', () {
      expect(reopen(const RecordAttendanceRoute(meeting: meeting)), [home]);
    });

    test("the servant's notebook restores it above home", () {
      expect(reopen(const ServantNotebookRoute()), [
        home,
        const ServantNotebookRoute(),
      ]);
    });

    test("the servant's notebook account restores it above home", () {
      expect(reopen(const ServantAccountRoute()), [
        home,
        const ServantAccountRoute(),
      ]);
    });

    for (final ownPage in const <AppRoute>[
      ServantOwnMedalsRoute(profileId: 'profile-1'),
      ServantOwnRuleRoute(profileId: 'profile-1', displayName: 'مينا'),
      OwnAnswersRoute(profileId: 'profile-1'),
    ]) {
      test("the servant's ${ownPage.path} opens his notebook", () {
        expect(reopen(ownPage), [home, const ServantNotebookRoute()]);
      });
    }

    test("the servant's own items return home", () {
      expect(reopen(const OwnItemsRoute(profileId: 'profile-1')), [home]);
    });

    test("a notebook member's page returns home", () {
      final member = ResolvedPersonInfo.fromPerson(person);

      expect(reopen(ServantMemberLookupRoute(person: member)), [home]);
    });

    test("a class's rules return home, as the address does not name the "
        'class', () {
      expect(reopen(const CohortRulesRoute(cohort: classCohort)), [home]);
    });

    test("a question's answers return home, as the address holds no text of "
        'the question', () {
      const route = CohortAnswersRoute(
        cohort: classCohort,
        question: CohortQuestion(
          key: 'q_00000001',
          question: RuleQuestion(
            text: 'اتعلمت إيه؟',
            answerKind: AnswerKind.text,
            visibility: AnswerVisibility.shared,
            countsInPoints: false,
          ),
          weekdays: {CoreWeekday.sunday},
          ruleId: 'rule-1',
          cohortName: 'رابعة',
        ),
      );

      expect(codec.encode([route]), Uri(path: CohortAnswersRoute.routePath));
      expect(route.analyticsProperties, {'cohort_kind': 'classCohort'});
      expect(reopen(route), [home]);
    });

    blocTest<PersonAnswersCubit, PersonAnswersState>(
      "a member's answers return home, and name nothing of him",
      build: () => PersonAnswersCubit(
        personRef: person.id,
        questionsApi: CoreQuestionsApi(http: FakeCoreServer().httpClient),
      ),
      verify: (answers) {
        final route = PersonAnswersRoute(
          cohort: classCohort,
          person: ResolvedPersonInfo.fromPerson(person),
          answers: answers,
        );

        expect(codec.encode([route]), Uri(path: PersonAnswersRoute.routePath));
        expect(route.analyticsProperties, {'cohort_kind': 'classCohort'});
        expect('$route', isNot(contains('PersonAnswersLoading')));
        expect(reopen(route), [home]);
      },
    );

    test("a class's rule editor returns home, as the address does not name "
        'the class', () {
      expect(
        reopen(const GroupRuleEditorRoute(cohort: classCohort, offered: [])),
        [home],
      );
    });

    test("an open rule returns home, as the address does not name it", () {
      const rule = GroupRule(
        id: 'rule-1',
        cohortId: 'cohort-1',
        cohortName: 'فصل رابعة',
        audiences: [GroupAudience.members],
        mode: GroupRuleMode.add,
        startsOn: '2026-12-01',
        canEdit: false,
        reaches: 28,
        current: GroupRuleVersion(effectiveDate: '2026-12-01', weekdays: []),
      );

      expect(reopen(const GroupRuleRoute(cohort: classCohort, rule: rule)), [
        home,
      ]);
    });

    test('«الأسئلة الثابتة» returns home, its address saying nothing of the '
        'rule', () {
      final week = RuleWeek.of(const []);

      expect(
        reopen(
          StandingQuestionsRoute(
            saved: week,
            week: week,
            oldAnswers: OldAnswersNotes(
              weekBeforeChange: week,
              from: const CairoDay(year: 2026, month: 12, day: 10),
              today: const CairoDay(year: 2026, month: 12, day: 10),
            ),
          ),
        ),
        [home],
      );
    });

    test("an answer returns home, as the address holds no words", () {
      const route = AnswerQuestionRoute(
        profileId: 'profile-1',
        question: QuestionToAnswer(
          day: '2026-12-22',
          itemKey: 'q_0a1b2c3d',
          seen: SeenQuestion(
            text: 'سؤال خاص',
            visibility: AnswerVisibility.private,
          ),
          answerKind: AnswerKind.text,
          isEditable: true,
        ),
      );

      expect(codec.encode([route]), Uri(path: route.path));
      expect(reopen(route), [home]);
    });

    group('«فصلي»', () {
      test('restores it above home while follow-up is on', () {
        expect(reopen(const ServantClassRoute(), isFollowUpOn: true), [
          home,
          const ServantClassRoute(),
        ]);
      });

      test('returns home while follow-up is off', () {
        expect(reopen(const ServantClassRoute()), [home]);
      });
    });

    test('local authentication keeps the screen it unlocks', () {
      const unlocking = BiometricsAuthRoute(next: ManageUsersRoute());

      expect(reopen(unlocking), [unlocking]);
    });

    test("local authentication keeps the unlocked screen's record", () {
      final unlocking = BiometricsAuthRoute(
        next: ViewPersonRoute(id: person.id),
      );

      expect(reopen(unlocking), [unlocking]);
    });
  });
}
