import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream.dart';
import 'package:church_admin/src/core/domain/entity/viewable_with_id.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/advanced_query.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/field_metadata.dart';
import 'package:graphql/client.dart';

import 'running_app.dart';

class AdvancedQueryCase {
  static const _firstResultsTimeout = Duration(seconds: 20);

  final String description;
  final AdvancedQuery query;
  final FieldMetadata field;

  const AdvancedQueryCase(this.description, this.query, this.field);

  /// Runs [query] the way the results screen does and returns why it failed,
  /// or null when the backend answered with results (an empty page counts).
  Future<String?> failureAgainstBackend() async {
    PaginatableStreamBase<ViewableWithID>? results;
    try {
      results = RunningApp.read(databaseServiceProvider).advancedQueryParser
          .createPaginatableStream(query);
      await results.first.timeout(_firstResultsTimeout);

      return null;
    } on OperationException catch (error) {
      final reasons = [
        ...error.graphqlErrors.map((graphqlError) => graphqlError.message),
        ?error.linkException?.toString(),
      ];

      return '$description: ${reasons.join('; ')}';
    } on Object catch (error) {
      return '$description: $error';
    } finally {
      await results?.dispose();
    }
  }
}
