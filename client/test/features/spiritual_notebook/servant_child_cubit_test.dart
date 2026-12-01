import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/church_admin.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockCoreSupervisionApi extends Mock implements CoreSupervisionApi {}

void main() {
  group('ServantChildCubit', () {
    late _MockCoreSupervisionApi supervisionApi;

    final fixedToday = DateTime.utc(2026, 12, 7);

    const linkedSummary = PersonSummary(
      personRef: 'person-1',
      linked: true,
      needsEncouragement: false,
      level: 2,
      part: 1,
      streak: 5,
    );
    const unlinkedSummary = PersonSummary(
      personRef: 'person-2',
      linked: false,
      needsEncouragement: false,
    );
    const last7Days = [
      DayRangeItem(day: '2026-12-06', complete: true, marked: true),
      DayRangeItem(day: '2026-12-07', complete: false, marked: true),
    ];
    const medals = MedalCollection(
      earned: [
        EarnedMedal(
          key: 'streak_7',
          category: 'streak',
          grade: 'bronze',
          awardedOn: '2026-12-05',
        ),
      ],
      locked: [],
    );

    setUp(() {
      supervisionApi = _MockCoreSupervisionApi();
    });

    blocTest<ServantChildCubit, ServantChildState>(
      'loading a linked person populates summary, last seven days, and medals',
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
        ).thenAnswer((_) async => last7Days);
        when(
          () => supervisionApi.getPersonMedals(linkedSummary.personRef),
        ).thenAnswer((_) async => medals);

        return ServantChildCubit(supervisionApi: supervisionApi);
      },
      act: (cubit) => withClock(
        Clock.fixed(fixedToday),
        () => cubit.loadPerson(linkedSummary.personRef),
      ),
      expect: () => const [
        ServantChildState(isLoading: true),
        ServantChildState(
          summary: linkedSummary,
          last7Days: last7Days,
          medals: medals,
        ),
      ],
    );

    blocTest<ServantChildCubit, ServantChildState>(
      'loading an unlinked person emits summary without fetching days or medals',
      build: () {
        when(
          () => supervisionApi.getPersonSummary(unlinkedSummary.personRef),
        ).thenAnswer((_) async => unlinkedSummary);

        return ServantChildCubit(supervisionApi: supervisionApi);
      },
      act: (cubit) => cubit.loadPerson(unlinkedSummary.personRef),
      expect: () => const [
        ServantChildState(isLoading: true),
        ServantChildState(summary: unlinkedSummary),
      ],
    );

    blocTest<ServantChildCubit, ServantChildState>(
      'loading an unsynced person marks personNotSynced true',
      build: () {
        when(
          () => supervisionApi.getPersonSummary(linkedSummary.personRef),
        ).thenThrow(const CorePersonNotSyncedException(message: 'not synced'));

        return ServantChildCubit(supervisionApi: supervisionApi);
      },
      act: (cubit) => cubit.loadPerson(linkedSummary.personRef),
      expect: () => const [
        ServantChildState(isLoading: true),
        ServantChildState(personNotSynced: true),
      ],
    );

    blocTest<ServantChildCubit, ServantChildState>(
      'loading a person when the feature is disabled marks featureDisabled true',
      build: () {
        when(
          () => supervisionApi.getPersonSummary(linkedSummary.personRef),
        ).thenThrow(const CoreFeatureDisabledException(message: 'disabled'));

        return ServantChildCubit(supervisionApi: supervisionApi);
      },
      act: (cubit) => cubit.loadPerson(linkedSummary.personRef),
      expect: () => const [
        ServantChildState(isLoading: true),
        ServantChildState(featureDisabled: true),
      ],
    );

    blocTest<ServantChildCubit, ServantChildState>(
      'sending encouragement marks encouragementSent true and returns null when sent includes the person',
      build: () {
        when(
          () => supervisionApi.encourage(
            cohortId: 'cohort-1',
            opId: any(named: 'opId'),
            personRefs: [linkedSummary.personRef],
            text: 'عاش يا بطل',
          ),
        ).thenAnswer(
          (_) async => EncouragementResult(
            sent: [linkedSummary.personRef],
            skippedReasons: const {},
          ),
        );

        return ServantChildCubit(supervisionApi: supervisionApi);
      },
      act: (cubit) async {
        final error = await cubit.sendEncouragement(
          cohortId: 'cohort-1',
          personRef: linkedSummary.personRef,
          text: 'عاش يا بطل',
        );
        expect(error, isNull);
      },
      expect: () => const [
        ServantChildState(isSendingEncouragement: true),
        ServantChildState(encouragementSent: true),
      ],
    );

    blocTest<ServantChildCubit, ServantChildState>(
      'sending encouragement returns the daily limit message when rate limited',
      build: () {
        when(
          () => supervisionApi.encourage(
            cohortId: 'cohort-1',
            opId: any(named: 'opId'),
            personRefs: [linkedSummary.personRef],
          ),
        ).thenThrow(
          const CoreRateLimitedException(
            retryAfterSeconds: 3600,
            message: 'rate limited',
          ),
        );

        return ServantChildCubit(supervisionApi: supervisionApi);
      },
      act: (cubit) async {
        final error = await cubit.sendEncouragement(
          cohortId: 'cohort-1',
          personRef: linkedSummary.personRef,
        );
        expect(error, 'وصلت للحد اليومي للتشجيع (٥ مرات يومياً)');
      },
      expect: () => const [
        ServantChildState(isSendingEncouragement: true),
        ServantChildState(),
      ],
    );
  });
}
