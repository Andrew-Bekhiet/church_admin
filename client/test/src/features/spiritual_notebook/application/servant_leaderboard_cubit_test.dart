import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_leaderboard_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_leaderboard_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_supervision_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/person_directory_resolver.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/leaderboard_data.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/leaderboard_entry.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/leaderboard_parts.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/leaderboard_period.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/resolved_person_info.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../fakes/fake_feature_flags_repo.dart';

class MockCoreSupervisionApi extends Mock implements CoreSupervisionApi {}

class MockPersonDirectoryResolver extends Mock
    implements PersonDirectoryResolver {}

void main() {
  final followUpOn = FakeFeatureFlagsRepo(
    enableSpiritualNotebookSupervision: true,
  );

  group('ServantLeaderboardCubit', () {
    late MockCoreSupervisionApi supervisionApi;
    late MockPersonDirectoryResolver personResolver;
    late Completer<LeaderboardData> pendingYearBoard;

    const followedEntry = LeaderboardEntry(
      rank: 1,
      name: 'ماركو مينا',
      points: 120,
      me: false,
      parts: LeaderboardParts(
        itemsDone: 40,
        itemsPoints: 40,
        completeDays: 10,
        completeDaysPoints: 50,
        books: 3,
        booksPoints: 30,
      ),
      personRef: 'person-1',
    );
    const yearBoard = LeaderboardData(
      period: LeaderboardPeriod.year,
      studyYear: 4,
      studyYears: [3, 4],
      items: [followedEntry],
    );
    const monthBoard = LeaderboardData(
      period: LeaderboardPeriod.month,
      studyYear: 4,
      studyYears: [3, 4],
      items: [],
    );

    setUpAll(() => registerFallbackValue(<String>[]));

    setUp(() {
      supervisionApi = MockCoreSupervisionApi();
      personResolver = MockPersonDirectoryResolver();
      pendingYearBoard = Completer();
      when(
        () => personResolver.resolveAll(any()),
      ).thenAnswer((_) async => const {});
    });

    blocTest<ServantLeaderboardCubit, ServantLeaderboardState>(
      "a board shows its rows with Church Admin's record of the people he "
      'follows',
      build: () {
        when(
          () => supervisionApi.getLeaderboard(studyYear: 4),
        ).thenAnswer((_) async => yearBoard);
        when(() => personResolver.resolveAll(['person-1'])).thenAnswer(
          (_) async => const {
            'person-1': ResolvedPersonInfo(
              personRef: 'person-1',
              displayName: 'ماركو مينا جرجس',
            ),
          },
        );

        return ServantLeaderboardCubit(
          supervisionApi: supervisionApi,
          featureFlags: followUpOn,
          personResolver: personResolver,
          studyYear: 4,
        );
      },
      act: (cubit) => cubit.load(),
      verify: (cubit) => expect(
        cubit.state,
        ServantLeaderboardLoaded(
          data: yearBoard,
          directory: const {
            'person-1': ResolvedPersonInfo(
              personRef: 'person-1',
              displayName: 'ماركو مينا جرجس',
            ),
          },
          period: LeaderboardPeriod.year,
          studyYear: 4,
        ),
      ),
    );

    blocTest<ServantLeaderboardCubit, ServantLeaderboardState>(
      'the period picked last wins over an answer still on its way',
      build: () {
        when(
          () => supervisionApi.getLeaderboard(),
        ).thenAnswer((_) => pendingYearBoard.future);
        when(
          () => supervisionApi.getLeaderboard(period: LeaderboardPeriod.month),
        ).thenAnswer((_) async => monthBoard);

        return ServantLeaderboardCubit(
          supervisionApi: supervisionApi,
          featureFlags: followUpOn,
          personResolver: personResolver,
        );
      },
      act: (cubit) async {
        final yearLoad = cubit.load();
        await cubit.load(period: LeaderboardPeriod.month);
        pendingYearBoard.complete(yearBoard);
        await yearLoad;
      },
      verify: (cubit) => expect(
        cubit.state,
        isA<ServantLeaderboardLoaded>().having(
          (loaded) => loaded.period,
          'period',
          LeaderboardPeriod.month,
        ),
      ),
    );

    blocTest<ServantLeaderboardCubit, ServantLeaderboardState>(
      'a board that is off shows as off',
      build: () {
        when(
          () => supervisionApi.getLeaderboard(),
        ).thenThrow(const CoreFeatureDisabledException(message: ''));

        return ServantLeaderboardCubit(
          supervisionApi: supervisionApi,
          featureFlags: followUpOn,
          personResolver: personResolver,
        );
      },
      act: (cubit) => cubit.load(),
      verify: (cubit) => expect(
        cubit.state,
        const ServantLeaderboardFeatureDisabled(
          period: LeaderboardPeriod.year,
        ),
      ),
    );

    blocTest<ServantLeaderboardCubit, ServantLeaderboardState>(
      'a failed load keeps the school years to pick from',
      build: () {
        when(
          () => supervisionApi.getLeaderboard(studyYear: 3),
        ).thenThrow(const CoreServerException(code: 'internal', message: ''));

        return ServantLeaderboardCubit(
          supervisionApi: supervisionApi,
          featureFlags: followUpOn,
          personResolver: personResolver,
        );
      },
      seed: () => ServantLeaderboardLoaded(
        data: yearBoard,
        directory: const {},
        period: LeaderboardPeriod.year,
        studyYear: 4,
      ),
      act: (cubit) => cubit.load(studyYear: 3),
      verify: (cubit) => expect(cubit.state.studyYears, [3, 4]),
    );
  });
}
