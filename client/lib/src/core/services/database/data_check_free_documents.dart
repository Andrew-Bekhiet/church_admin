import 'package:church_admin/src/core/domain/entity/viewable_with_id.dart';
import 'package:church_admin/src/core/services/database/dao_base.dart';
import 'package:church_admin/src/core/services/database/dao_bases/streamable_dao_parameters.dart';
import 'package:church_admin/src/core/services/database/data_checks_document_transformer.dart';
import 'package:gql/ast.dart';

mixin DataCheckFreeDocuments<T extends ViewableWithID> on DAOBase<T> {
  @override
  DocumentNode transformDocument(
    DocumentNode document, {
    StreamableDAOParameters<T>? parameters,
  }) => DataChecksDocumentTransformer.removeDataChecksIfDisabled(
    super.transformDocument(document, parameters: parameters),
  );
}
