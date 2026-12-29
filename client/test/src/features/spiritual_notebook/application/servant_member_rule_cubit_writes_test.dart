import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/bible_books_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_member_rule_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_member_rule_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_group_rules_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_supervision_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/bible_book.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/bible_testament.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_servant_permission.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_user_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_weekday.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../fakes/fake_feature_flags_repo.dart';

class MockCoreSupervisionApi extends Mock implements CoreSupervisionApi {}

class MockCoreGroupRulesApi extends Mock implements CoreGroupRulesApi {}

void main() {
  final followUpOn = FakeFeatureFlagsRepo(
    enableSpiritualNotebookSupervision: true,
  );

  group('ServantMemberRuleCubit writes and reads', () {
    late MockCoreSupervisionApi supervisionApi;
    late MockCoreGroupRulesApi groupRulesApi;

    const classCohort = CoreCohort(
      id: 'cohort-1',
      ref: 'cls:class-1',
      name: 'فصل رابعة',
      kind: CoreCohortKind.classCohort,
      parentRef: 'svc:service-1',
      deleted: false,
    );
    const ruleSetter = CoreUserRole(
      isPriest: false,
      churchWide: {},
      byCohortRef: {
        'svc:service-1': {
          CoreServantPermission.view,
          CoreServantPermission.setRule,
        },
      },
    );
    const prayer = RuleItem(
      key: 'prayer_prime',
      type: CoreItemType.check,
      target: 1,
      core: true,
    );
    const programRule = RuleView(
      source: RuleSource.program,
      setByKind: 'program',
      weekdays: [
        RuleWeekday(weekday: 0, items: [prayer]),
      ],
      offeredItems: [prayer],
    );
    const loaded = ServantMemberRuleLoaded(
      today: CairoDay(year: 2026, month: 12, day: 22),
      rule: programRule,
      canSetRule: true,
    );

    const acts = BibleBook(
      code: 'ACT',
      name: 'أعمال الرسل',
      chapters: 28,
      testament: BibleTestament.newTestament,
    );
    const effectiveDate = CairoDay(year: 2026, month: 12, day: 8);
    final today = Clock.fixed(DateTime.utc(2026, 12, 1, 10));

    setUpAll(() => registerFallbackValue(<RuleWeekday>[]));

    setUp(() {
      supervisionApi = MockCoreSupervisionApi();
      groupRulesApi = MockCoreGroupRulesApi();
      when(
        () => supervisionApi.getPersonRule('person-1'),
      ).thenAnswer((_) async => programRule);
    });

    ServantMemberRuleCubit buildCubit() => ServantMemberRuleCubit(
      supervisionApi: supervisionApi,
      groupRulesApi: groupRulesApi,
      featureFlags: followUpOn,
      personRef: 'person-1',
      role: ruleSetter,
      cohort: classCohort,
    );

    blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
      'the same days from another first day are a new write',
      build: () {
        when(
          () => supervisionApi.setPersonRule(
            personRef: 'person-1',
            opId: any(named: 'opId'),
            effectiveDate: any(named: 'effectiveDate'),
            weekdays: any(named: 'weekdays'),
          ),
        ).thenThrow(const CoreNetworkException(message: 'offline'));

        return buildCubit();
      },
      seed: () => loaded,
      act: (cubit) => withClock(today, () async {
        await cubit.saveRule();
        cubit.chooseStart(effectiveDate);
        await cubit.saveRule();
      }),
      verify: (_) => expect(
        verify(
          () => supervisionApi.setPersonRule(
            personRef: 'person-1',
            opId: captureAny(named: 'opId'),
            effectiveDate: any(named: 'effectiveDate'),
            weekdays: any(named: 'weekdays'),
          ),
        ).captured.toSet(),
        hasLength(2),
      ),
    );

    blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
      'books that failed are read again when asked',
      build: () {
        final answers = <Future<List<BibleBook>> Function()>[
          () async => throw const CoreNetworkException(message: 'offline'),
          () async => [acts],
        ];
        when(
          groupRulesApi.getBibleBooks,
        ).thenAnswer((_) => answers.removeAt(0)());

        return buildCubit();
      },
      seed: () => loaded,
      act: (cubit) async {
        await cubit.loadBooks();
        await cubit.loadBooks();
      },
      verify: (cubit) => expect(
        (cubit.state as ServantMemberRuleLoaded).bibleBooks,
        isA<BibleBooksLoaded>().having((read) => read.books, 'books', [acts]),
      ),
    );

    blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
      'books on their way are not asked for twice',
      build: () {
        when(groupRulesApi.getBibleBooks).thenAnswer((_) async => [acts]);

        return buildCubit();
      },
      seed: () => loaded,
      act: (cubit) => Future.wait([cubit.loadBooks(), cubit.loadBooks()]),
      verify: (_) => verify(groupRulesApi.getBibleBooks).called(1),
    );
  });
}
