import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_member_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_member_outcome.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_member_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_supervision_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_range_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/encouragement_result.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/encouragement_skip_reason.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal_category.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal_collection.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal_grade.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/person_summary.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/progress_snapshot.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../fakes/fake_feature_flags_repo.dart';

class MockCoreSupervisionApi extends Mock implements CoreSupervisionApi {}

void main() {
  final followUpOn = FakeFeatureFlagsRepo(
    enableSpiritualNotebookSupervision: true,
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

    setUp(() {
      supervisionApi = MockCoreSupervisionApi();
      when(
        () => supervisionApi.getPersonRule(any()),
      ).thenThrow(offline);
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
      verify: (cubit) => expect(
        cubit.state,
        ServantMemberLoaded.from(
          loaded,
          encouragementSent: true,
          outcome: const EncouragementSent(),
        ),
      ),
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
        ServantMemberLoaded.from(
          loaded,
          outcome: const EncouragementSkipped(
            EncouragementSkipReason.outsideAssignment,
          ),
        ),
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
        isA<ServantMemberLoaded>().having(
          (page) => (page.outcome! as EncouragementFailed).error,
          'error',
          isA<CoreRateLimitedException>(),
        ),
      ),
    );

    blocTest<ServantMemberCubit, ServantMemberState>(
      'one day that cannot be read gives nothing to show',
      build: () {
        when(
          () => supervisionApi.getPersonDay('person-1', '2026-12-07'),
        ).thenThrow(const CoreForbiddenException(message: ''));

        return ServantMemberCubit(
          supervisionApi: supervisionApi,
          featureFlags: followUpOn,
        );
      },
      act: (cubit) async =>
          dayGiven = await cubit.tryFetchPersonDay('person-1', '2026-12-07'),
      verify: (_) => expect(dayGiven, isNull),
    );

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
