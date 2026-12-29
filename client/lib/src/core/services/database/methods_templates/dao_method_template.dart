import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:gql/ast.dart';
import 'package:meta/meta.dart';

@immutable
abstract class DAOMethodTemplate<TParsed> {
  final String? _operationName;

  final DocumentNode document;
  final Json? variables;
  final TParsed? Function(Json)? parserFn;

  String? get effectiveOperationName =>
      _operationName ??
      document.definitions
          .whereType<OperationDefinitionNode>()
          .first
          .name
          ?.value;

  const DAOMethodTemplate({
    required this.document,
    this._operationName,
    this.variables,
    this.parserFn,
  });
}
