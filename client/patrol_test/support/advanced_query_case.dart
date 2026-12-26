import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter/foundation.dart';
import 'package:graphql/client.dart';

class AdvancedQueryCase {
  static const _firstResultsTimeout = Duration(seconds: 20);

  final String description;
  final AdvancedQuery query;
  final FieldMetadata field;

  const AdvancedQueryCase(this.description, this.query, this.field);

  /// Runs [query] the way the results screen does and returns why it failed,
  /// or null when the backend answered with results (an empty page counts).
  ///
  /// Hasura can leave a subscription without its first result when many start
  /// and stop together, so an unanswered query is asked once more, after the
  /// rest of its batch has finished.
  Future<String?> failureAgainstBackend() async {
    try {
      try {
        await _receiveFirstResults();
      } on TimeoutException {
        debugPrint('E2E unanswered query, asking again: $description');
        await _receiveFirstResults();
      }

      return null;
    } on OperationException catch (error) {
      final reasons = [
        ...error.graphqlErrors.map((graphqlError) => graphqlError.message),
        ?error.linkException?.toString(),
      ];

      return '$description: ${reasons.join('; ')}';
    } on Object catch (error) {
      return '$description: $error';
    }
  }

  Future<void> _receiveFirstResults() async {
    final results = DatabaseService.I.advancedQueryParser
        .createPaginatableStream(query);
    try {
      await results.first.timeout(_firstResultsTimeout);
    } finally {
      await results.dispose();
    }
  }
}
