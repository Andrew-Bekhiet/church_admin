import 'dart:collection';

import 'package:collection/collection.dart';

import 'advanced_query_case.dart';

extension AdvancedQueryCaseBatches on Iterable<AdvancedQueryCase> {
  /// Hasura answers subscriptions of one parameterized query from a shared
  /// poller, and when several start at the same instant one can be left
  /// without a first result. Each queried type has its own list and count
  /// operations, so cases of distinct types never share a query.
  Iterable<List<AdvancedQueryCase>> batchesOfDistinctQueriedTypes({
    required int maxSize,
  }) sync* {
    final pendingCasesOfEachType = groupListsBy(
      (queryCase) => queryCase.query.queryableType,
    ).values.map(Queue.of).toList();

    while (pendingCasesOfEachType.any((pending) => pending.isNotEmpty)) {
      final typesWithMostPendingCasesFirst = pendingCasesOfEachType
          .where((pending) => pending.isNotEmpty)
          .sortedBy<num>((pending) => -pending.length);
      yield [
        for (final pending in typesWithMostPendingCasesFirst.take(maxSize))
          pending.removeFirst(),
      ];
    }
  }
}
