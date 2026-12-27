import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/features/advanced_search/application/advanced_queries_metadata.dart';
import 'package:church_admin/src/features/advanced_search/application/queryable_fields.dart';
import 'package:church_admin/src/features/advanced_search/application/searchable_types.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/string_operator.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/advanced_query_known_backend_gaps.dart';
import 'support/advanced_query_matrix.dart';
import 'support/advanced_search_robot.dart';
import 'support/e2e_app.dart';
import 'support/e2e_backend.dart';
import 'support/e2e_journey.dart';
import 'support/e2e_users.dart';

void main() {
  E2eJourney.test(
    'every field and operator the advanced search offers runs on the backend',
    ($) async {
      final tester = $.tester;
      const concurrentQueries = 8;

      void step(String description) => debugPrint('E2E STEP: $description');

      final servicesCount =
          (((await E2eBackend.hasuraQuery(
                        '{ servicesAggregate { aggregate { count } } }',
                      ))['servicesAggregate']
                      as Map)['aggregate']
                  as Map)['count']
              as int;

      step('admin signs in');
      await E2eUsers.recordUpToDateSpiritDataOf(E2eBackend.adminEmail);
      await E2eApp.launchSignedOut($);
      await E2eApp.signInToHome(tester, email: E2eBackend.adminEmail);

      step('a person search by name finds nobody with an unknown name');
      final search = AdvancedSearchRobot(tester);
      await search.open();
      await search.enterValue('no-such-person-e2e');
      expect(await search.searchAndReadResultsCount(), 0);
      await search.backToQuery();

      step('a service search for any name finds every service');
      await search.searchIn(AdvancedQueriesMetadata().service);
      await search.filterBy(ServiceFields().name);
      await search.useOperator(StringOperator.isNotEmpty);
      expect(await search.searchAndReadResultsCount(), servicesCount);
      await search.backToQuery();

      step('every type, field and operator the screen offers runs');
      final matrix = AdvancedQueryMatrix(
        globalProviderContainer.read(QueryableFields.provider),
        globalProviderContainer.read(SearchableTypes.provider),
      );
      final cases = [...matrix.filterCases, ...matrix.orderByCases];
      final failures = [...matrix.unbuildableCases];
      final knownGapsNowPassing = <String>[];
      final started = Stopwatch()..start();
      for (final batch in cases.slices(concurrentQueries)) {
        final outcomes = await Future.wait(
          batch.map(
            (queryCase) async =>
                (queryCase, await queryCase.failureAgainstBackend()),
          ),
        );
        for (final (queryCase, failure) in outcomes) {
          final knownGap = AdvancedQueryKnownBackendGaps.missingPieceBehind(
            queryCase.field,
          );
          switch ((knownGap, failure)) {
            case (null, final failure?):
              failures.add(failure);
            case (final knownGap?, null):
              knownGapsNowPassing.add('${queryCase.description} ($knownGap)');
            case _:
          }
        }
      }
      debugPrint(
        'E2E advanced query matrix: ${cases.length} queries, '
        '${failures.length} failures, '
        '${knownGapsNowPassing.length} known gaps now passing '
        'in ${started.elapsed}',
      );
      for (final failure in failures) {
        debugPrint('E2E broken query: $failure');
      }
      expect(failures, isEmpty, reason: failures.join('\n'));
      expect(
        knownGapsNowPassing,
        isEmpty,
        reason:
            'remove these from AdvancedQueryKnownBackendGaps:\n'
            '${knownGapsNowPassing.join('\n')}',
      );

      await E2eApp.signOut(tester);
      await E2eApp.finish(tester);
    },
    timeout: const Timeout(Duration(minutes: 15)),
  );
}
