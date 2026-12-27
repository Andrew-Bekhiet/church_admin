import 'package:church_admin/src/core/services/database/dao_base.dart';
import 'package:church_admin/src/core/services/database/methods_templates/delete_single_by_id_config.dart';
import 'package:church_admin/src/core/services/database/string_to_uuid.dart';
import 'package:church_admin/src/features/data_entry/domain/models/viewable_with_id.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:meta/meta.dart';

mixin DeletableDAO<T extends ViewableWithID> on DAOBase<T> {
  @protected
  DeleteSingleByIdConfig<T> get baseDeleteSingleByIdConfig;

  Future<T?> deleteById({required String id}) {
    final deleteSingleByIdConfig = baseDeleteSingleByIdConfig;

    return graphQLClient.mutateAndReturnParsedNullable(
      deleteSingleByIdConfig.operationOptions ??
          MutationOptions(
            document: transformDocument(deleteSingleByIdConfig.document),
            operationName: deleteSingleByIdConfig.effectiveOperationName,
            variables:
                deleteSingleByIdConfig.variables ??
                deleteSingleByIdConfig.varsConstructor?.call(id: id.toUuid()) ??
                {},
            parserFn:
                deleteSingleByIdConfig.parserFn ??
                ((data) => db.parser.parseSingleOrNull(data, fromJson)),
          ),
    );
  }
}
