import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream_request.dart';
import 'package:church_admin/src/core/services/database/dao_bases/full_crud_dao.dart';
import 'package:church_admin/src/core/services/database/dao_bases/streamable_dao_parameters.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/classes/__generated__/mutations.gql.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/classes/__generated__/queries.gql.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/classes/__generated__/subscriptions.gql.dart';
import 'package:church_admin/src/core/services/database/methods_templates/create_object_config.dart';
import 'package:church_admin/src/core/services/database/methods_templates/delete_single_by_id_config.dart';
import 'package:church_admin/src/core/services/database/methods_templates/stream_all_config.dart';
import 'package:church_admin/src/core/services/database/methods_templates/stream_count_config.dart';
import 'package:church_admin/src/core/services/database/methods_templates/stream_single_by_id_config.dart';
import 'package:church_admin/src/core/services/database/methods_templates/update_object_config.dart';
import 'package:church_admin/src/core/services/database/string_to_uuid.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/order_by.dart';
import 'package:church_admin/src/features/data_entry/domain/models/class.dart';
import 'package:church_admin/src/features/data_entry/domain/models/study_year.dart';
import 'package:graphql/client.dart';
import 'package:uuid/uuid.dart' show UuidValue;

class ClassesDAO extends FullCRUDDAO<Class> {
  @override
  late final StreamAllConfig<Class> baseStreamAllConfig = StreamAllConfig(
    document: documentNodeSubscriptionwatchAllClasses,
    transformRequest: _streamAllVarsConstructor,
  );
  @override
  late final StreamCountConfig<Class> baseStreamCountConfig =
      const StreamCountConfig(
        document: documentNodeSubscriptionwatchClassesCount,
      );
  @override
  late final StreamSingleByIdConfig<Class> baseStreamSingleByIdConfig =
      StreamSingleByIdConfig(
        document: documentNodeSubscriptionwatchClass,
        varsConstructor: _streamSingleByIdVarsConstructor,
      );
  @override
  late final DeleteSingleByIdConfig<Class> baseDeleteSingleByIdConfig =
      DeleteSingleByIdConfig(
        document: documentNodeMutationdeleteClass,
        varsConstructor: _deleteSingleByIdVarsConstructor,
      );
  @override
  late final UpdateObjectConfig<Class> baseUpdateObjectConfig =
      UpdateObjectConfig(
        document: documentNodeMutationupdateClass,
        varsConstructor: _updateClassVarsConstructor,
      );
  @override
  late final CreateObjectConfig<Class> baseCreateObjectConfig =
      CreateObjectConfig(
        document: documentNodeMutationinsertClass,
        varsConstructor: _createClassVarsConstructor,
      );

  ClassesDAO({required super.db}) : super(fromJson: Class.fromJson);

  Json _streamAllVarsConstructor(
    PaginatableStreamRequest<Class, StreamableDAOParameters<Class>?> request,
  ) {
    final orderBy = request.param?.orderBy;

    return db.varsTransformer.transformrequestForPagination(
      request,
      overrideOrderBy: (orderBy?.isEmpty ?? true)
          ? [
              OrderBy(
                field: ClassFields().studyYear.redirectTo(
                  StudyYearFields().order,
                ),
              ),
              OrderBy(
                field: ClassFields().serviceGender,
                value: OrderByValue.desc,
              ),
              OrderBy(field: ClassFields().name),
            ]
          : null,
    );
  }

  Json _streamSingleByIdVarsConstructor({required UuidValue id}) =>
      Variables_Subscription_watchClass(id: id).toJson();

  Json _createClassVarsConstructor({required Class newObject}) =>
      Variables_Mutation_insertClass(
        newClass: newObject.toInsertInput(),
      ).toJson();

  Json _updateClassVarsConstructor({
    required Class newObject,
    required Class oldObject,
  }) => Variables_Mutation_updateClass(
    classId: newObject.id.toUuid(),
    newClass: newObject.toUpdateInput(oldObject: oldObject),
  ).toJson();

  Json _deleteSingleByIdVarsConstructor({required UuidValue id}) =>
      Variables_Mutation_deleteClass(classId: id).toJson();

  Future<List<Class>> getClassesForService({required String serviceId}) async {
    final result = await graphQLClient.queryAndReturnParsed(
      QueryOptions(
        document: documentNodeQueryclassesForService,
        operationName: 'classesForService',
        variables: Variables_Query_classesForService(
          serviceId: serviceId.toUuid(),
        ).toJson(),
        parserFn: Query_classesForService.fromJson,
      ),
    );

    return result.classes
        .map((class$) => Class.fromJson(class$.toJson()))
        .toList();
  }
}
