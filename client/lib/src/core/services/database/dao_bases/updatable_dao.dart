import 'package:church_admin/src/core/services/database/dao_base.dart';
import 'package:church_admin/src/core/services/database/methods_templates/update_object_config.dart';
import 'package:church_admin/src/features/data_entry/domain/models/viewable_with_id.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:meta/meta.dart';

mixin UpdatableDAO<T extends ViewableWithID> on DAOBase<T> {
  @protected
  UpdateObjectConfig<T> get baseUpdateObjectConfig;

  Future<T?> updateObject({
    required T newObject,
    required T oldObject,
  }) {
    if (newObject == oldObject) return Future.value(newObject);
    // if (delta.isEmpty) return Future.value(newObject);

    final updateObjectConfig = baseUpdateObjectConfig;

    return graphQLClient.mutateAndReturnParsedNullable(
      updateObjectConfig.operationOptions ??
          MutationOptions(
            document: transformDocument(updateObjectConfig.document),
            operationName: updateObjectConfig.effectiveOperationName,
            variables:
                updateObjectConfig.variables ??
                updateObjectConfig.varsConstructor?.call(
                  newObject: newObject,
                  oldObject: oldObject,
                ) ??
                {},
            parserFn:
                updateObjectConfig.parserFn ??
                ((data) => db.parser.parseSingleOrNull(data, fromJson)),
          ),
    );
  }
}
