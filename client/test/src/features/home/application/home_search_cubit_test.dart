import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/features/data_entry/domain/models/area.dart';
import 'package:church_admin/src/features/data_entry/domain/models/family.dart';
import 'package:church_admin/src/features/home/application/home_search_cubit.dart';
import 'package:church_admin/src/features/home/application/home_search_state.dart';
import 'package:church_admin/src/features/home/domain/models/home_search_results.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../fakes/fake_logging_service.dart';
import '../../../fakes/recording_analytics_provider.dart';
import '../support/fake_home_dao.dart';

void main() {
  const family = Family(id: '1', name: 'family');
  const area = Area(id: '2', name: 'area');
  const query = 'anyone';

  late FakeHomeDao dao;
  late RecordingAnalyticsProvider analytics;

  setUp(() {
    dao = FakeHomeDao();
    analytics = RecordingAnalyticsProvider();
  });

  HomeSearchCubit buildCubit() => HomeSearchCubit(
    homeDao: dao,
    analyticsService: AnalyticsService([analytics], FakeLoggingService()),
  );

  group('HomeSearchCubit', () {
    blocTest<HomeSearchCubit, HomeSearchState>(
      'an empty query is idle and never reaches the DAO',
      build: buildCubit,
      act: (cubit) => cubit.search(''),
      wait: HomeSearchCubit.debounceDuration,
      expect: () => [isA<HomeSearchIdle>()],
      verify: (_) => expect(dao.queries, isEmpty),
    );

    blocTest<HomeSearchCubit, HomeSearchState>(
      'clearing the query goes back to idle',
      build: buildCubit,
      act: (cubit) async {
        cubit.search('typed');
        await Future<void>.delayed(
          HomeSearchCubit.debounceDuration + const Duration(milliseconds: 50),
        );
        cubit.search('');
      },
      wait: HomeSearchCubit.debounceDuration,
      verify: (cubit) => expect(cubit.state, isA<HomeSearchIdle>()),
    );

    blocTest<HomeSearchCubit, HomeSearchState>(
      'a query with results lists its sections',
      setUp: () => dao.results = const HomeSearchResults(
        families: [family],
        areas: [area],
      ),
      build: buildCubit,
      act: (cubit) => cubit.search(query),
      wait: HomeSearchCubit.debounceDuration,
      expect: () => [
        isA<HomeSearchLoading>(),
        isA<HomeSearchFound>().having(
          (found) => found.sections,
          'sections',
          dao.results.sections,
        ),
      ],
    );

    blocTest<HomeSearchCubit, HomeSearchState>(
      'a search is tracked by its length and result count, not its text',
      setUp: () => dao.results = const HomeSearchResults(
        families: [family],
        areas: [area],
      ),
      build: buildCubit,
      act: (cubit) => cubit.search(query),
      wait: HomeSearchCubit.debounceDuration,
      verify: (_) => expect(
        analytics.trackedEvents.single,
        isA<HomeSearchRun>()
            .having((event) => event.queryLength, 'queryLength', query.length)
            .having(
              (event) => event.state,
              'state',
              isA<HomeSearchFound>().having(
                (found) => found.sections.length,
                'section count',
                dao.results.sections.length,
              ),
            ),
      ),
    );

    blocTest<HomeSearchCubit, HomeSearchState>(
      'a query without results is nothing found',
      build: buildCubit,
      act: (cubit) => cubit.search('nobody'),
      wait: HomeSearchCubit.debounceDuration,
      expect: () => [
        isA<HomeSearchLoading>(),
        isA<HomeSearchNothingFound>(),
      ],
    );

    blocTest<HomeSearchCubit, HomeSearchState>(
      'a DAO error is failed',
      setUp: () => dao.error = StateError('offline'),
      build: buildCubit,
      act: (cubit) => cubit.search(query),
      wait: HomeSearchCubit.debounceDuration,
      expect: () => [
        isA<HomeSearchLoading>(),
        isA<HomeSearchFailed>().having(
          (failed) => failed.error,
          'error',
          dao.error,
        ),
      ],
    );

    blocTest<HomeSearchCubit, HomeSearchState>(
      'repeating the same query does not search again',
      build: buildCubit,
      act: (cubit) async {
        cubit.search('same');
        await Future<void>.delayed(
          HomeSearchCubit.debounceDuration + const Duration(milliseconds: 50),
        );
        cubit.search('same');
      },
      wait: HomeSearchCubit.debounceDuration,
      verify: (_) => expect(dao.queries, ['same']),
    );

    blocTest<HomeSearchCubit, HomeSearchState>(
      'retyping a query right after clearing it still searches',
      setUp: () => dao.results = const HomeSearchResults(families: [family]),
      build: buildCubit,
      act: (cubit) async {
        cubit.search('a');
        await Future<void>.delayed(
          HomeSearchCubit.debounceDuration + const Duration(milliseconds: 50),
        );
        cubit.search('');
        await Future<void>.delayed(HomeSearchCubit.debounceDuration ~/ 5);
        cubit.search('a');
      },
      wait: HomeSearchCubit.debounceDuration * 2,
      verify: (cubit) => expect(cubit.state, isA<HomeSearchFound>()),
    );

    blocTest<HomeSearchCubit, HomeSearchState>(
      'clearing the query while a search is in flight ends idle',
      setUp: () => dao.gate = Completer(),
      build: buildCubit,
      act: (cubit) async {
        cubit.search('slow');
        await Future<void>.delayed(
          HomeSearchCubit.debounceDuration + const Duration(milliseconds: 50),
        );
        cubit.search('');
        await Future<void>.delayed(const Duration(milliseconds: 20));
        dao.gate?.complete(const HomeSearchResults(families: [family]));
      },
      wait: const Duration(milliseconds: 100),
      verify: (cubit) => expect(cubit.state, isA<HomeSearchIdle>()),
    );

    blocTest<HomeSearchCubit, HomeSearchState>(
      'clearing the query goes idle without waiting for the pending search',
      setUp: () => dao.gate = Completer(),
      build: buildCubit,
      act: (cubit) async {
        cubit.search('slow');
        await Future<void>.delayed(
          HomeSearchCubit.debounceDuration + const Duration(milliseconds: 50),
        );
        cubit.search('');
      },
      wait: const Duration(milliseconds: 100),
      expect: () => [isA<HomeSearchLoading>(), isA<HomeSearchIdle>()],
    );
  });
}
