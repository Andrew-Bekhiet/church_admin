import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockCoreSupervisionApi extends Mock implements CoreSupervisionApi {}

void main() {
  group('ServantLeaderboardCubit', () {
    late _MockCoreSupervisionApi supervisionApi;

    const entry = LeaderboardEntry(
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
    const yearLeaderboard = LeaderboardData(
      period: 'year',
      studyYear: 2026,
      studyYears: [2025, 2026],
      items: [entry],
    );
    const monthLeaderboard = LeaderboardData(
      period: 'month',
      studyYear: 2026,
      studyYears: [2025, 2026],
      items: [entry],
    );
    const serverError = CoreServerException(
      code: 'internal',
      message: 'database stack trace',
      statusCode: 500,
    );

    setUp(() {
      supervisionApi = _MockCoreSupervisionApi();
    });

    blocTest<ServantLeaderboardCubit, ServantLeaderboardState>(
      'loading the leaderboard populates data and updates selectedStudyYear',
      build: () {
        when(
          () => supervisionApi.getLeaderboard(),
        ).thenAnswer((_) async => yearLeaderboard);

        return ServantLeaderboardCubit(supervisionApi: supervisionApi);
      },
      act: (cubit) => cubit.load(),
      expect: () => const [
        ServantLeaderboardState(isLoading: true),
        ServantLeaderboardState(
          selectedStudyYear: 2026,
          data: yearLeaderboard,
        ),
      ],
    );

    blocTest<ServantLeaderboardCubit, ServantLeaderboardState>(
      'loading the leaderboard marks featureDisabled true when the feature is disabled',
      build: () {
        when(
          () => supervisionApi.getLeaderboard(),
        ).thenThrow(const CoreFeatureDisabledException(message: 'disabled'));

        return ServantLeaderboardCubit(supervisionApi: supervisionApi);
      },
      act: (cubit) => cubit.load(),
      expect: () => const [
        ServantLeaderboardState(isLoading: true),
        ServantLeaderboardState(featureDisabled: true),
      ],
    );

    blocTest<ServantLeaderboardCubit, ServantLeaderboardState>(
      'loading the leaderboard emits a sanitized error message on API failure',
      build: () {
        when(() => supervisionApi.getLeaderboard()).thenThrow(serverError);

        return ServantLeaderboardCubit(supervisionApi: supervisionApi);
      },
      act: (cubit) => cubit.load(),
      expect: () => [
        const ServantLeaderboardState(isLoading: true),
        ServantLeaderboardState(errorMessage: serverError.userMessage),
      ],
    );

    blocTest<ServantLeaderboardCubit, ServantLeaderboardState>(
      'switching from year to month ignores the slower year response',
      build: () => ServantLeaderboardCubit(supervisionApi: supervisionApi),
      act: (cubit) async {
        final yearCompleter = Completer<LeaderboardData>();
        final monthCompleter = Completer<LeaderboardData>();

        when(
          () => supervisionApi.getLeaderboard(),
        ).thenAnswer((_) => yearCompleter.future);
        when(
          () => supervisionApi.getLeaderboard(period: 'month'),
        ).thenAnswer((_) => monthCompleter.future);

        final yearLoad = cubit.load();
        final monthLoad = cubit.load(period: 'month');

        monthCompleter.complete(monthLeaderboard);
        await monthLoad;
        yearCompleter.complete(yearLeaderboard);
        await yearLoad;
      },
      expect: () => const [
        ServantLeaderboardState(isLoading: true),
        ServantLeaderboardState(isLoading: true, period: 'month'),
        ServantLeaderboardState(
          period: 'month',
          selectedStudyYear: 2026,
          data: monthLeaderboard,
        ),
      ],
    );
  });
}
