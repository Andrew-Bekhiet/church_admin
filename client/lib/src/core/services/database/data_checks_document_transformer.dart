import 'package:church_admin/src/core/services/database/graphql_visitors/data_check_selection_remover.dart';
import 'package:church_admin/src/features/advanced_search/application/queryable_fields.dart';
import 'package:gql/ast.dart';

class DataChecksDocumentTransformer {
  static final _documentsWithoutDataChecks = Expando<DocumentNode>();

  final QueryableFields _queryableFields;

  const DataChecksDocumentTransformer(this._queryableFields);

  DocumentNode removeDataChecksIfDisabled(DocumentNode document) {
    if (_queryableFields.areDataChecksEnabled) {
      return document;
    }

    return _documentsWithoutDataChecks[document] ??=
        DataCheckSelectionRemover.removeFrom(document);
  }
}
