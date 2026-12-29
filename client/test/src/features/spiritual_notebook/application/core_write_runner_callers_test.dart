import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/cohort_rules_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/cohort_rules_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/group_rule_editor_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/group_rule_editor_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_cohort_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_cohort_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_library_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_library_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_member_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_member_rule_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_member_rule_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_member_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_requests_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_requests_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_group_rules_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_supervision_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/add_book_sheet_result.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/bible_book.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/bible_testament.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_summary.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_user_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_audience.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_mode.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_version.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal_collection.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/new_rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/person_summary.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/servant_cohort_filter.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../fakes/fake_feature_flags_repo.dart';
import '../support/fake_core_server.dart';
import '../support/servant_requests_fixtures.dart';

void main() {
  const today = CairoDay(year: 2026, month: 12, day: 10);
  final noon = Clock.fixed(DateTime.utc(2026, 12, 10, 10));
  final flags = FakeFeatureFlagsRepo(
    enableSpiritualNotebookSupervision: true,
    enableSpiritualNotebookGroupRules: true,
  );
  const cohort = CoreCohort(
    id: 'cohort-1',
    ref: 'cls:class-1',
    name: 'فصل رابعة',
    kind: CoreCohortKind.classCohort,
    deleted: false,
    canSetRule: true,
  );

  late FakeCoreServer server;

  CoreSupervisionApi supervisionApi() =>
      CoreSupervisionApi(http: server.httpClient);

  int distinctOpIds() => {
    for (final request in server.requests)
      (request.data as Map<String, dynamic>)['op_id'],
  }.length;

  void loseEveryAnswerTo(String path) =>
      server.reply(path, [const FakeCoreReply.offline()]);

  setUp(() => server = FakeCoreServer());

  const rule = GroupRule(
    id: 'rule-1',
    cohortId: 'cohort-1',
    cohortName: 'فصل رابعة',
    audiences: [GroupAudience.members],
    mode: GroupRuleMode.add,
    startsOn: '2026-12-01',
    canEdit: true,
    reaches: 28,
    current: GroupRuleVersion(effectiveDate: '2026-12-01', weekdays: []),
  );

  group(
    'A write sent again after other content was tried takes a new op_id:',
    () {
      blocTest<CohortRulesCubit, CohortRulesState>(
        'ending a rule on a day, on another, then on the first again',
        build: () {
          loseEveryAnswerTo('/v1/cohorts/cohort-1/rules/rule-1/end');

          return CohortRulesCubit(
            cohort: cohort,
            groupRulesApi: CoreGroupRulesApi(http: server.httpClient),
            featureFlags: flags,
          );
        },
        seed: () => const CohortRulesLoaded(
          rules: [rule],
          offered: [],
          today: today,
          canSetRule: true,
        ),
        act: (cubit) async {
          await cubit.endRule(rule, today);
          await cubit.endRule(rule, today.plusDays(1));
          await cubit.endRule(rule, today);
        },
        verify: (_) => expect(distinctOpIds(), 3),
      );

      blocTest<CohortRulesCubit, CohortRulesState>(
        'ending a rule again on the same day after the list was read again',
        build: () {
          loseEveryAnswerTo('/v1/cohorts/cohort-1/rules/rule-1/end');
          server.reply('/v1/cohorts/cohort-1/rules', [
            const FakeCoreReply(200, {
              'items': <Object>[],
              'offered': <Object>[],
            }),
          ]);

          return CohortRulesCubit(
            cohort: cohort,
            groupRulesApi: CoreGroupRulesApi(http: server.httpClient),
            featureFlags: flags,
          );
        },
        seed: () => const CohortRulesLoaded(
          rules: [rule],
          offered: [],
          today: today,
          canSetRule: true,
        ),
        act: (cubit) async {
          await cubit.endRule(rule, today);
          await cubit.load();
          await cubit.endRule(rule, today);
        },
        verify: (_) => expect({
          for (final request in server.requestsTo(
            '/v1/cohorts/cohort-1/rules/rule-1/end',
          ))
            (request.data as Map<String, dynamic>)['op_id'],
        }, hasLength(2)),
      );

      blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
        'saving an edited rule from a day, from another, then from the first again',
        build: () {
          loseEveryAnswerTo('/v1/cohorts/cohort-1/rules/rule-1');

          return withClock(
            noon,
            () => GroupRuleEditorCubit(
              cohort: cohort,
              offered: const [],
              rule: rule,
              groupRulesApi: CoreGroupRulesApi(http: server.httpClient),
            ),
          );
        },
        act: (cubit) => withClock(noon, () async {
          cubit.addItem(
            const NewReadingItem(
              book: BibleBook(
                code: 'ACT',
                name: 'أعمال الرسل',
                chapters: 28,
                testament: BibleTestament.newTestament,
              ),
              fromChapter: 1,
              toChapter: 28,
              chaptersPerDay: 1,
            ),
          );
          await cubit.save();
          cubit.chooseStart(today.plusDays(1));
          await cubit.save();
          cubit.chooseStart(today);
          await cubit.save();
        }),
        verify: (_) => expect(distinctOpIds(), 3),
      );

      const memberRule = ServantMemberRuleLoaded(
        today: CairoDay(year: 2026, month: 12, day: 22),
        rule: RuleView(
          source: RuleSource.program,
          setByKind: 'program',
          weekdays: [],
          offeredItems: [],
        ),
        canSetRule: true,
      );

      ServantMemberRuleCubit buildMemberRuleCubit() => ServantMemberRuleCubit(
        personRef: 'person-1',
        cohort: cohort,
        supervisionApi: supervisionApi(),
        groupRulesApi: CoreGroupRulesApi(http: server.httpClient),
        featureFlags: flags,
        role: CoreUserRole.none,
      );

      blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
        'saving a member rule from a day, from another, then from the first again',
        build: () {
          loseEveryAnswerTo('/v1/people/person-1/rule');

          return buildMemberRuleCubit();
        },
        seed: () => memberRule,
        act: (cubit) => withClock(noon, () async {
          await cubit.saveRule();
          cubit.chooseStart(today.plusDays(1));
          await cubit.saveRule();
          cubit.chooseStart(today);
          await cubit.saveRule();
        }),
        verify: (_) => expect(distinctOpIds(), 3),
      );

      const noRequests = ServantRequestsLoaded(
        linkRequests: [],
        editRequests: [],
        directory: {},
      );

      ServantRequestsCubit buildRequestsCubit() => ServantRequestsCubit(
        supervisionApi: supervisionApi(),
        personResolver: MockPersonDirectoryResolver(),
      );

      blocTest<ServantRequestsCubit, ServantRequestsState>(
        'approving a join as one person, as another, then as the first again',
        build: () {
          loseEveryAnswerTo('/v1/link-requests/link-1/approve');

          return buildRequestsCubit();
        },
        seed: () => noRequests,
        act: (cubit) async {
          for (final personRef in ['person-1', 'person-2', 'person-1']) {
            await cubit.approveLink(
              ServantRequestsFixtures.provisionalLink,
              personRef: personRef,
            );
          }
        },
        verify: (_) => expect(distinctOpIds(), 3),
      );

      blocTest<ServantRequestsCubit, ServantRequestsState>(
        'rejecting an edit with one reason, another, then the first again',
        build: () {
          loseEveryAnswerTo('/v1/edit-requests/edit-1/reject');

          return buildRequestsCubit();
        },
        seed: () => noRequests,
        act: (cubit) async {
          for (final reason in ['الاسم غلط', 'الرقم غلط', 'الاسم غلط']) {
            await cubit.rejectEdit(
              ServantRequestsFixtures.firstEdit,
              reason: reason,
            );
          }
        },
        verify: (_) => expect(distinctOpIds(), 3),
      );
    },
  );

  group('A write that adds something keeps its op_id:', () {
    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'a new group rule saved again from its first day is not created twice',
      build: () {
        loseEveryAnswerTo('/v1/cohorts/cohort-1/rules');

        return withClock(
          noon,
          () => GroupRuleEditorCubit(
            cohort: cohort,
            offered: const [],
            groupRulesApi: CoreGroupRulesApi(http: server.httpClient),
          ),
        );
      },
      act: (cubit) => withClock(noon, () async {
        cubit.addItem(
          const NewReadingItem(
            book: BibleBook(
              code: 'ACT',
              name: 'أعمال الرسل',
              chapters: 28,
              testament: BibleTestament.newTestament,
            ),
            fromChapter: 1,
            toChapter: 28,
            chaptersPerDay: 1,
          ),
        );
        await cubit.save();
        cubit.chooseStart(today.plusDays(1));
        await cubit.save();
        cubit.chooseStart(today);
        await cubit.save();
      }),
      verify: (_) => expect(distinctOpIds(), 2),
    );

    blocTest<ServantMemberCubit, ServantMemberState>(
      'the same words to one member keep their op_id',
      build: () {
        loseEveryAnswerTo('/v1/cohorts/cohort-1/encourage');

        return ServantMemberCubit(
          supervisionApi: supervisionApi(),
          featureFlags: flags,
        );
      },
      seed: () => const ServantMemberLoaded(
        summary: PersonSummary(
          personRef: 'person-1',
          linked: true,
          needsEncouragement: true,
        ),
        lastSevenDays: [],
        medals: MedalCollection(earned: [], locked: []),
      ),
      act: (cubit) async {
        for (final text in ['وحشتنا', 'مستنيينك', 'وحشتنا']) {
          await cubit.sendEncouragement(
            cohortId: 'cohort-1',
            personRef: 'person-1',
            text: text,
          );
        }
      },
      verify: (_) => expect(distinctOpIds(), 2),
    );

    blocTest<ServantCohortCubit, ServantCohortState>(
      'the same words to all who need it keep their op_id',
      build: () {
        loseEveryAnswerTo('/v1/cohorts/cohort-1/encourage');

        return ServantCohortCubit(
          supervisionApi: supervisionApi(),
          featureFlags: flags,
          personResolver: MockPersonDirectoryResolver(),
        );
      },
      seed: () => const ServantCohortLoaded(
        cohortId: 'cohort-1',
        summary: CohortSummary(
          cohortId: 'cohort-1',
          day: '2026-12-10',
          items: [],
        ),
        directory: {},
        filter: ServantCohortFilter.all,
      ),
      act: (cubit) async {
        for (final text in ['وحشتونا', 'مستنيينكم', 'وحشتونا']) {
          await cubit.encourageAllNeeding(text: text);
        }
      },
      verify: (_) => expect(distinctOpIds(), 2),
    );
  });

  blocTest<ServantLibraryCubit, ServantLibraryState>(
    'a book added again after another was tried keeps its op_id, so it is not '
    'added twice',
    build: () {
      loseEveryAnswerTo('/v1/library/books');

      return ServantLibraryCubit(
        supervisionApi: supervisionApi(),
        role: const CoreUserRole(
          isPriest: true,
          churchWide: {},
          byCohortRef: {},
        ),
      );
    },
    seed: () => const ServantLibraryLoaded(books: [], canManageBooks: true),
    act: (cubit) async {
      for (final url in [
        'https://a.test',
        'https://b.test',
        'https://a.test',
      ]) {
        await cubit.addBook(
          AddBookSheetResult(title: 'كتاب', driveUrl: url, notify: false),
        );
      }
    },
    verify: (_) => expect(distinctOpIds(), 2),
  );
}
