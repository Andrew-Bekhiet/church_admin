import 'package:church_admin/src/core/services/database/methods_templates/dao_method_template.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:gql/ast.dart';
import 'package:graphql/client.dart';
import 'package:meta/meta.dart';
import 'package:uuid/uuid.dart' show UuidValue;

@immutable
class DeleteSingleByIdConfig<T> extends DAOMethodTemplate<T?> {
  final DeleteSingleByIdConfigVarsConstructor? varsConstructor;

  final MutationOptions<T>? operationOptions;

  const DeleteSingleByIdConfig({
    required super.document,
    this.varsConstructor,
    this.operationOptions,
    super.operationName,
    super.variables,
    super.parserFn,
  });

  DeleteSingleByIdConfig<T> copyWith({
    DocumentNode? document,
    String? operationName,
    Json? variables,
    DeleteSingleByIdConfigVarsConstructor? varsConstructor,
    MutationOptions<T>? operationOptions,
    T? Function(Json)? parserFn,
  }) {
    return DeleteSingleByIdConfig(
      document: document ?? this.document,
      operationName: operationName ?? super.effectiveOperationName,
      variables: variables ?? this.variables,
      varsConstructor: varsConstructor ?? this.varsConstructor,
      operationOptions: operationOptions ?? this.operationOptions,
      parserFn: parserFn ?? this.parserFn,
    );
  }
}

typedef DeleteSingleByIdConfigVarsConstructor = Json Function({
  required UuidValue id,
});
