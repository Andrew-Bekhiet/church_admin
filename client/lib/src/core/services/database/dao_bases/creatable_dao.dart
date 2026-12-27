import 'package:church_admin/src/core/services/database/dao_base.dart';
import 'package:church_admin/src/core/services/database/methods_templates/create_object_config.dart';
import 'package:church_admin/src/features/data_entry/domain/models/viewable_with_id.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:meta/meta.dart';

mixin CreatableDAO<T extends ViewableWithID> on DAOBase<T> {
  @protected
  CreateObjectConfig<T> get baseCreateObjectConfig;

  Future<T> createObject({
    required T newObject,
  }) {
    final createObjectConfig = baseCreateObjectConfig;

    return graphQLClient.mutateAndReturnParsed(
      createObjectConfig.operationOptions ??
          MutationOptions(
            document: transformDocument(createObjectConfig.document),
            operationName: createObjectConfig.effectiveOperationName,
            variables:
                createObjectConfig.variables ??
                createObjectConfig.varsConstructor?.call(
                  newObject: newObject,
                ) ??
                {},
            parserFn:
                createObjectConfig.parserFn ??
                ((data) => db.parser.parseSingle(data, fromJson)),
          ),
    );
  }
}
