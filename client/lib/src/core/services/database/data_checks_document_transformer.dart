import 'package:church_admin/src/core/repos/feature_flags_repository.dart';
import 'package:church_admin/src/core/services/database/graphql_visitors/data_check_selection_remover.dart';
import 'package:gql/ast.dart';

class DataChecksDocumentTransformer {
  static final _documentsWithoutDataChecks = Expando<DocumentNode>();

  static DocumentNode removeDataChecksIfDisabled(DocumentNode document) {
    if (FeatureFlagsRepository.I.enableDataChecks) {
      return document;
    }

    return _documentsWithoutDataChecks[document] ??=
        DataCheckSelectionRemover.removeFrom(document);
  }
}
