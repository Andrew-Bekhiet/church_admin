import 'package:church_admin/src/core/services/database/methods_templates/dao_method_template.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:gql/ast.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:meta/meta.dart';

@immutable
class StreamCountConfig<T> extends DAOMethodTemplate<int> {
  final SubscriptionOptions<int>? operationOptions;

  @override
  int Function(Json)? get parserFn => super.parserFn as int Function(Json)?;

  const StreamCountConfig({
    required super.document,
    this.operationOptions,
    super.operationName,
    super.variables,
    int Function(Json)? super.parserFn,
  });

  StreamCountConfig<T> copyWith({
    DocumentNode? document,
    String? operationName,
    Json? variables,
    SubscriptionOptions<int>? operationOptions,
    int Function(Json)? parserFn,
  }) {
    return StreamCountConfig<T>(
      document: document ?? this.document,
      operationName: operationName ?? super.effectiveOperationName,
      variables: variables ?? this.variables,
      operationOptions: operationOptions ?? this.operationOptions,
      parserFn: parserFn ?? this.parserFn,
    );
  }
}
