import 'package:church_admin/src/core/services/database/dao_bases/full_crud_dao.dart';
import 'package:church_admin/src/core/services/database/data_check_free_documents.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/stores/__generated__/mutations.gql.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/stores/__generated__/subscriptions.gql.dart';
import 'package:church_admin/src/core/services/database/methods_templates/create_object_config.dart';
import 'package:church_admin/src/core/services/database/methods_templates/delete_single_by_id_config.dart';
import 'package:church_admin/src/core/services/database/methods_templates/stream_all_config.dart';
import 'package:church_admin/src/core/services/database/methods_templates/stream_count_config.dart';
import 'package:church_admin/src/core/services/database/methods_templates/stream_single_by_id_config.dart';
import 'package:church_admin/src/core/services/database/methods_templates/update_object_config.dart';
import 'package:church_admin/src/core/services/database/string_to_uuid.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/data_entry/domain/models/store.dart';
import 'package:church_admin/src/features/entity_kit/domain/object_edit/object_update_not_saved_exception.dart';
import 'package:uuid/enums.dart';
import 'package:uuid/uuid.dart' show UuidValue;

class StoresDAO extends FullCRUDDAO<Store> with DataCheckFreeDocuments<Store> {
  @override
  late final StreamAllConfig<Store> baseStreamAllConfig = const StreamAllConfig(
    document: documentNodeSubscriptionwatchAllStores,
  );

  @override
  late final StreamCountConfig<Store> baseStreamCountConfig =
      const StreamCountConfig(
        document: documentNodeSubscriptionwatchStoresCount,
      );

  @override
  late final StreamSingleByIdConfig<Store> baseStreamSingleByIdConfig =
      StreamSingleByIdConfig(
        document: documentNodeSubscriptionwatchStore,
        varsConstructor: _streamSingleByIdVarsConstructor,
      );

  @override
  late final DeleteSingleByIdConfig<Store> baseDeleteSingleByIdConfig =
      DeleteSingleByIdConfig(
        document: documentNodeMutationdeleteStore,
        varsConstructor: _deleteSingleByIdVarsConstructor,
      );

  @override
  late final UpdateObjectConfig<Store> baseUpdateObjectConfig =
      UpdateObjectConfig(
        document: documentNodeMutationupdateStore,
        varsConstructor: _updateStoreVarsConstructor,
        parserFn: (data) =>
            db.parser.parseSingleOrNull(data, fromJson, 'updateStoresByPk'),
      );

  @override
  late final CreateObjectConfig<Store> baseCreateObjectConfig =
      CreateObjectConfig(
        document: documentNodeMutationinsertStore,
        varsConstructor: _createStoreVarsConstructor,
      );

  StoresDAO({required super.db}) : super(fromJson: Store.fromJson);

  Json _streamSingleByIdVarsConstructor({required UuidValue id}) =>
      Variables_Subscription_watchStore(id: id).toJson();

  Json _createStoreVarsConstructor({required Store newObject}) =>
      Variables_Mutation_insertStore(
        newStore: newObject.toInsertInput(),
      ).toJson();

  Json _updateStoreVarsConstructor({
    required Store newObject,
    required Store oldObject,
  }) {
    final updateInput = newObject.toUpdateInput(oldObject);

    return Variables_Mutation_updateStore(
      storeId: newObject.id.toUuid(),
      newStore: updateInput,
      addressId: newObject.address?.id?.toUuid() ?? Namespace.nil.uuidValue,
      newAddress: newObject.address?.toUpdateInput(
        oldObject.address ??
            (throw ObjectUpdateNotSavedException(newObject.id)),
      ),
      updateAddress: newObject.address != oldObject.address,
      updateStore: updateInput.toJson().values.nonNulls.isNotEmpty,
    ).toJson();
  }

  Json _deleteSingleByIdVarsConstructor({required UuidValue id}) =>
      Variables_Mutation_deleteStore(storeId: id).toJson();
}
