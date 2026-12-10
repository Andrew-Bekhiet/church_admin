import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/church_admin.dart';
import 'package:clock/clock.dart';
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
    final readDay = DayView(
      day: lastSevenDays.last.day,
      editable: false,
      items: const [],
      complete: false,
      progress: ProgressSnapshot.fromJson(const {}),
    );
    DayView? dayGiven;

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
      seed: () => ServantMemberEncouraged.from(loaded),
      act: (cubit) => cubit.reloadRule(linkedSummary.personRef),
      expect: () => [
        isA<ServantMemberEncouraged>().having((s) => s.rule, 'rule', rule),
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

    blocTest<ServantMemberCubit, ServantMemberState>(
      'a linked person shows his summary, his last seven Cairo days and his '
      'medals',
      build: () {
        when(
          () => supervisionApi.getPersonSummary(linkedSummary.personRef),
        ).thenAnswer((_) async => linkedSummary);
        when(
          () => supervisionApi.getPersonDayRange(
            linkedSummary.personRef,
            from: '2026-12-01',
            to: '2026-12-07',
          ),
        ).thenAnswer((_) async => lastSevenDays);
        when(
          () => supervisionApi.getPersonMedals(linkedSummary.personRef),
        ).thenAnswer((_) async => medals);

        return ServantMemberCubit(
          supervisionApi: supervisionApi,
          featureFlags: followUpOn,
        );
      },
      // 23:30 UTC on 6 December is already 7 December in Cairo.
      act: (cubit) => withClock(
        Clock.fixed(DateTime.utc(2026, 12, 6, 23, 30)),
        () => cubit.loadPerson(linkedSummary.personRef),
      ),
      verify: (cubit) => expect(cubit.state, loaded),
    );

    blocTest<ServantMemberCubit, ServantMemberState>(
      'a person who has not activated the app shows as unlinked',
      build: () {
        when(() => supervisionApi.getPersonSummary('person-2')).thenAnswer(
          (_) async => const PersonSummary(
            personRef: 'person-2',
            linked: false,
            needsEncouragement: false,
          ),
        );

        return ServantMemberCubit(
          supervisionApi: supervisionApi,
          featureFlags: followUpOn,
        );
      },
      act: (cubit) => cubit.loadPerson('person-2'),
      verify: (cubit) => expect(cubit.state, const ServantMemberUnlinked()),
    );

    blocTest<ServantMemberCubit, ServantMemberState>(
      'a person the Core does not hold yet shows as not synced',
      build: () {
        when(
          () => supervisionApi.getPersonSummary('person-3'),
        ).thenThrow(const CorePersonNotSyncedException(message: ''));

        return ServantMemberCubit(
          supervisionApi: supervisionApi,
          featureFlags: followUpOn,
        );
      },
      act: (cubit) => cubit.loadPerson('person-3'),
      verify: (cubit) => expect(cubit.state, const ServantMemberNotSynced()),
    );

    blocTest<ServantMemberCubit, ServantMemberState>(
      'a person whose notebook is off shows it as off',
      build: () {
        when(
          () => supervisionApi.getPersonSummary('person-4'),
        ).thenThrow(const CoreFeatureDisabledException(message: ''));

        return ServantMemberCubit(
          supervisionApi: supervisionApi,
          featureFlags: followUpOn,
        );
      },
      act: (cubit) => cubit.loadPerson('person-4'),
      verify: (cubit) =>
          expect(cubit.state, const ServantMemberFeatureDisabled()),
    );

    blocTest<ServantMemberCubit, ServantMemberState>(
      'a person who cannot be read says why',
      build: () {
        when(
          () => supervisionApi.getPersonSummary(linkedSummary.personRef),
        ).thenThrow(offline);

        return ServantMemberCubit(
          supervisionApi: supervisionApi,
          featureFlags: followUpOn,
        );
      },
      act: (cubit) => cubit.loadPerson(linkedSummary.personRef),
      verify: (cubit) =>
          expect(cubit.state, const ServantMemberLoadFailed(offline)),
    );

    blocTest<ServantMemberCubit, ServantMemberState>(
      'an encouragement the Core sent shows as sent',
      build: () {
        when(
          () => supervisionApi.encourage(
            cohortId: 'cohort-1',
            opId: any(named: 'opId'),
            personRefs: [linkedSummary.personRef],
            text: 'وحشتنا',
          ),
        ).thenAnswer(
          (_) async => EncouragementResult(
            sent: [linkedSummary.personRef],
            skippedReasons: const {},
          ),
        );

        return ServantMemberCubit(
          supervisionApi: supervisionApi,
          featureFlags: followUpOn,
        );
      },
      seed: () => loaded,
      act: (cubit) => cubit.sendEncouragement(
        cohortId: 'cohort-1',
        personRef: linkedSummary.personRef,
        text: 'وحشتنا',
      ),
      verify: (cubit) =>
          expect(cubit.state, ServantMemberEncouraged.from(loaded)),
    );

    blocTest<ServantMemberCubit, ServantMemberState>(
      'an encouragement the Core skipped shows the reason',
      build: () {
        when(
          () => supervisionApi.encourage(
            cohortId: 'cohort-1',
            opId: any(named: 'opId'),
            personRefs: [linkedSummary.personRef],
            text: any(named: 'text'),
          ),
        ).thenAnswer(
          (_) async => EncouragementResult(
            sent: const [],
            skippedReasons: {linkedSummary.personRef: 'outside_assignment'},
          ),
        );

        return ServantMemberCubit(
          supervisionApi: supervisionApi,
          featureFlags: followUpOn,
        );
      },
      seed: () => loaded,
      act: (cubit) => cubit.sendEncouragement(
        cohortId: 'cohort-1',
        personRef: linkedSummary.personRef,
      ),
      verify: (cubit) => expect(
        cubit.state,
        ServantMemberEncouragementSkipped.from(loaded, 'outside_assignment'),
      ),
    );

    blocTest<ServantMemberCubit, ServantMemberState>(
      'an encouragement over the daily limit reports the refusal',
      build: () {
        when(
          () => supervisionApi.encourage(
            cohortId: 'cohort-1',
            opId: any(named: 'opId'),
            personRefs: [linkedSummary.personRef],
            text: any(named: 'text'),
          ),
        ).thenThrow(
          const CoreRateLimitedException(retryAfterSeconds: 60, message: ''),
        );

        return ServantMemberCubit(
          supervisionApi: supervisionApi,
          featureFlags: followUpOn,
        );
      },
      seed: () => loaded,
      act: (cubit) => cubit.sendEncouragement(
        cohortId: 'cohort-1',
        personRef: linkedSummary.personRef,
      ),
      verify: (cubit) => expect(
        cubit.state,
        isA<ServantMemberEncourageFailed>().having(
          (failed) => failed.error,
          'error',
          isA<CoreRateLimitedException>(),
        ),
      ),
    );

    test('one day that cannot be read gives nothing to show', () async {
      when(
        () => supervisionApi.getPersonDay('person-1', '2026-12-07'),
      ).thenThrow(const CoreForbiddenException(message: ''));
      final cubit = ServantMemberCubit(
        supervisionApi: supervisionApi,
        featureFlags: followUpOn,
      );
      addTearDown(cubit.close);

      final day = await cubit.tryFetchPersonDay('person-1', '2026-12-07');

      expect(day, isNull);
    });

    blocTest<ServantMemberCubit, ServantMemberState>(
      'one day that is read is given to show',
      build: () {
        when(
          () => supervisionApi.getPersonDay(
            linkedSummary.personRef,
            readDay.day,
          ),
        ).thenAnswer((_) async => readDay);

        return ServantMemberCubit(
          supervisionApi: supervisionApi,
          featureFlags: followUpOn,
        );
      },
      seed: () => loaded,
      act: (cubit) async => dayGiven = await cubit.tryFetchPersonDay(
        linkedSummary.personRef,
        readDay.day,
      ),
      verify: (_) => expect(dayGiven, readDay),
    );
  });
}
