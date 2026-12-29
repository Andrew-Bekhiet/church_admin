import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_member_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_member_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/person_summary.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../fakes/fake_feature_flags_repo.dart';
import '../support/medal_fixtures.dart';
import '../support/servant_requests_fixtures.dart';

/// A member's medals come with his page: their read fails it, and trying
/// again brings them.
void main() {
  group('ServantMemberCubit medals', () {
    final followUpOn = FakeFeatureFlagsRepo(
      enableSpiritualNotebookSupervision: true,
    );
    const summary = PersonSummary(
      personRef: 'person-1',
      linked: true,
      needsEncouragement: false,
    );
    const offline = CoreNetworkException(message: 'Offline');
    final today = Clock.fixed(DateTime.utc(2026, 12, 7, 10));

    late MockCoreSupervisionApi supervisionApi;

    setUp(() {
      supervisionApi = MockCoreSupervisionApi();
      when(
        () => supervisionApi.getPersonSummary(summary.personRef),
      ).thenAnswer((_) async => summary);
      when(
        () => supervisionApi.getPersonDayRange(
          summary.personRef,
          from: any(named: 'from'),
          to: any(named: 'to'),
        ),
      ).thenAnswer((_) async => const []);
      when(
        () => supervisionApi.getPersonRule(summary.personRef),
      ).thenThrow(offline);
    });

    blocTest<ServantMemberCubit, ServantMemberState>(
      'his page fails when his medals cannot be read',
      build: () {
        when(
          () => supervisionApi.getPersonMedals(summary.personRef),
        ).thenThrow(offline);

        return ServantMemberCubit(
          supervisionApi: supervisionApi,
          featureFlags: followUpOn,
        );
      },
      act: (cubit) =>
          withClock(today, () => cubit.loadPerson(summary.personRef)),
      expect: () => [
        const ServantMemberLoading(),
        const ServantMemberLoadFailed(offline),
      ],
    );

    blocTest<ServantMemberCubit, ServantMemberState>(
      'trying again after his medals failed shows them',
      build: () => ServantMemberCubit(
        supervisionApi: supervisionApi,
        featureFlags: followUpOn,
      ),
      act: (cubit) => withClock(today, () async {
        when(
          () => supervisionApi.getPersonMedals(summary.personRef),
        ).thenThrow(offline);
        await cubit.loadPerson(summary.personRef);
        when(
          () => supervisionApi.getPersonMedals(summary.personRef),
        ).thenAnswer((_) async => MedalFixtures.some);
        await cubit.loadPerson(summary.personRef);
      }),
      skip: 2,
      expect: () => [
        const ServantMemberLoading(),
        const ServantMemberLoaded(
          summary: summary,
          lastSevenDays: [],
          medals: MedalFixtures.some,
        ),
      ],
    );
  });
}
