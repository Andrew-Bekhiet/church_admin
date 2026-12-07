import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/church_admin.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockCoreSupervisionApi extends Mock implements CoreSupervisionApi {}

void main() {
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
          category: 'streak',
          grade: 'bronze',
          awardedOn: '2026-12-05',
        ),
      ],
      locked: [],
    );
    const loaded = ServantMemberLoaded(
      summary: linkedSummary,
      lastSevenDays: lastSevenDays,
      medals: medals,
    );

    setUp(() {
      supervisionApi = MockCoreSupervisionApi();
    });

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

        return ServantMemberCubit(supervisionApi: supervisionApi);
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

        return ServantMemberCubit(supervisionApi: supervisionApi);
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

        return ServantMemberCubit(supervisionApi: supervisionApi);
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

        return ServantMemberCubit(supervisionApi: supervisionApi);
      },
      act: (cubit) => cubit.loadPerson('person-4'),
      verify: (cubit) =>
          expect(cubit.state, const ServantMemberFeatureDisabled()),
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

        return ServantMemberCubit(supervisionApi: supervisionApi);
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

        return ServantMemberCubit(supervisionApi: supervisionApi);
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

        return ServantMemberCubit(supervisionApi: supervisionApi);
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
      final cubit = ServantMemberCubit(supervisionApi: supervisionApi);
      addTearDown(cubit.close);

      final day = await cubit.tryFetchPersonDay('person-1', '2026-12-07');

      expect(day, isNull);
    });
  });
}
