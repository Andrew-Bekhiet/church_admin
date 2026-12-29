import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_member_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_member_outcome.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_member_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_supervision_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_range_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal_category.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal_collection.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal_grade.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/person_summary.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../fakes/fake_feature_flags_repo.dart';

class MockCoreSupervisionApi extends Mock implements CoreSupervisionApi {}

void main() {
  final followUpOn = FakeFeatureFlagsRepo(
    enableSpiritualNotebookSupervision: true,
  );
  final groupRulesOn = FakeFeatureFlagsRepo(
    enableSpiritualNotebookSupervision: true,
    enableSpiritualNotebookGroupRules: true,
  );

  group('ServantMemberCubit', () {
    late MockCoreSupervisionApi supervisionApi;

    const linkedSummary = PersonSummary(
      personRef: 'person-1',
      linked: true,
      needsEncouragement: false,
      level: 2,
      part: 1,
      streak: 5,
    );
    const lastSevenDays = [
      DayRangeItem(day: '2026-12-06', complete: true, marked: true),
      DayRangeItem(day: '2026-12-07', complete: false, marked: true),
    ];
    const medals = MedalCollection(
      earned: [
        EarnedMedal(
          key: 'streak_7',
          category: MedalCategory.streak,
          grade: MedalGrade.bronze,
          awardedOn: CairoDay(year: 2026, month: 12, day: 5),
        ),
      ],
      locked: [],
    );
    const loaded = ServantMemberLoaded(
      summary: linkedSummary,
      lastSevenDays: lastSevenDays,
      medals: medals,
    );
    const offline = CoreNetworkException(message: 'offline');

    const rule = RuleView(
      source: RuleSource.personal,
      setByKind: 'account',
      weekdays: [],
      offeredItems: [],
    );

    setUp(() {
      supervisionApi = MockCoreSupervisionApi();
      when(
        () => supervisionApi.getPersonRule(any()),
      ).thenThrow(offline);
    });

    void answerHisPage() {
      when(
        () => supervisionApi.getPersonSummary(linkedSummary.personRef),
      ).thenAnswer((_) async => linkedSummary);
      when(
        () => supervisionApi.getPersonDayRange(
          linkedSummary.personRef,
          from: any(named: 'from'),
          to: any(named: 'to'),
        ),
      ).thenAnswer((_) async => lastSevenDays);
      when(
        () => supervisionApi.getPersonMedals(linkedSummary.personRef),
      ).thenAnswer((_) async => medals);
    }

    blocTest<ServantMemberCubit, ServantMemberState>(
      'his rule comes with his page',
      build: () {
        answerHisPage();
        when(
          () => supervisionApi.getPersonRule(linkedSummary.personRef),
        ).thenAnswer((_) async => rule);

        return ServantMemberCubit(
          supervisionApi: supervisionApi,
          featureFlags: groupRulesOn,
        );
      },
      act: (cubit) => cubit.loadPerson(linkedSummary.personRef),
      verify: (cubit) => expect(
        cubit.state,
        isA<ServantMemberLoaded>().having((s) => s.rule, 'rule', rule),
      ),
    );

    blocTest<ServantMemberCubit, ServantMemberState>(
      'his page shows without his rule when the rule cannot be read',
      build: () {
        answerHisPage();

        return ServantMemberCubit(
          supervisionApi: supervisionApi,
          featureFlags: groupRulesOn,
        );
      },
      act: (cubit) => cubit.loadPerson(linkedSummary.personRef),
      verify: (cubit) => expect(
        cubit.state,
        isA<ServantMemberLoaded>().having((s) => s.rule, 'rule', isNull),
      ),
    );

    blocTest<ServantMemberCubit, ServantMemberState>(
      'his rule read again replaces the one shown',
      build: () {
        when(
          () => supervisionApi.getPersonRule(linkedSummary.personRef),
        ).thenAnswer((_) async => rule);

        return ServantMemberCubit(
          supervisionApi: supervisionApi,
          featureFlags: groupRulesOn,
        );
      },
      seed: () => loaded,
      act: (cubit) => cubit.reloadRule(linkedSummary.personRef),
      expect: () => [loaded.withRule(rule)],
    );

    blocTest<ServantMemberCubit, ServantMemberState>(
      'with group rules off his page comes without his rule',
      build: () {
        answerHisPage();
        when(
          () => supervisionApi.getPersonRule(linkedSummary.personRef),
        ).thenAnswer((_) async => rule);

        return ServantMemberCubit(
          supervisionApi: supervisionApi,
          featureFlags: followUpOn,
        );
      },
      act: (cubit) => cubit.loadPerson(linkedSummary.personRef),
      verify: (cubit) => expect(
        cubit.state,
        isA<ServantMemberLoaded>().having((s) => s.rule, 'rule', isNull),
      ),
    );

    blocTest<ServantMemberCubit, ServantMemberState>(
      'with group rules off his rule is not read again',
      build: () {
        when(
          () => supervisionApi.getPersonRule(linkedSummary.personRef),
        ).thenAnswer((_) async => rule);

        return ServantMemberCubit(
          supervisionApi: supervisionApi,
          featureFlags: followUpOn,
        );
      },
      seed: () => loaded,
      act: (cubit) => cubit.reloadRule(linkedSummary.personRef),
      expect: () => const <ServantMemberState>[],
    );

    blocTest<ServantMemberCubit, ServantMemberState>(
      'his rule read again keeps an encouragement shown as sent',
      build: () {
        when(
          () => supervisionApi.getPersonRule(linkedSummary.personRef),
        ).thenAnswer((_) async => rule);

        return ServantMemberCubit(
          supervisionApi: supervisionApi,
          featureFlags: groupRulesOn,
        );
      },
      seed: () => ServantMemberLoaded.from(
        loaded,
        encouragementSent: true,
        outcome: const EncouragementSent(),
      ),
      act: (cubit) => cubit.reloadRule(linkedSummary.personRef),
      expect: () => [
        isA<ServantMemberLoaded>()
            .having((s) => s.rule, 'rule', rule)
            .having((s) => s.outcome, 'outcome', const EncouragementSent()),
      ],
    );

    blocTest<ServantMemberCubit, ServantMemberState>(
      'his rule that cannot be read again keeps the one shown',
      build: () => ServantMemberCubit(
        supervisionApi: supervisionApi,
        featureFlags: groupRulesOn,
      ),
      seed: () => loaded.withRule(rule),
      act: (cubit) => cubit.reloadRule(linkedSummary.personRef),
      expect: () => const <ServantMemberState>[],
    );
  });
}
