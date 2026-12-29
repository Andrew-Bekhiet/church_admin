import 'package:church_admin/src/core/services/database/dao_bases/streamable_dao.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/areas_dao.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/metadata/districts_dao.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/streets_dao.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/filter.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/primitive_operator.dart';
import 'package:church_admin/src/features/data_entry/domain/models/area.dart';
import 'package:church_admin/src/features/data_entry/domain/models/district.dart';
import 'package:church_admin/src/features/data_entry/domain/models/relationships/areas_streets.dart';
import 'package:church_admin/src/features/data_entry/domain/models/street.dart';
import 'package:church_admin/src/features/data_entry/domain/models/viewable_with_id.dart';
import 'package:church_admin/src/features/data_entry/presentation/viewable_object_list_controller.dart';
import 'package:uuid/uuid.dart' show Uuid;

class AddressPlaceCatalog {
  final AreasDAO _areas;
  final StreetsDAO _streets;
  final DistrictsDAO _districts;

  const AddressPlaceCatalog({
    required this._areas,
    required this._streets,
    required this._districts,
  });

  ViewableObjectListController<District> districtsMatching(
    Stream<String?> search,
  ) => _listControllerOf(_districts, search);

  ViewableObjectListController<Street> streetsMatching(
    Stream<String?> search, {
    Area? inArea,
  }) => _listControllerOf(
    _streets,
    search,
    where: [
      if (inArea != null)
        Filter(
          StreetFields().areasRel.redirectTo(AreasStreetsFields().areaId),
          PrimitiveOperator.eq,
          inArea.id,
        ),
    ],
  );

  ViewableObjectListController<Area> areasMatching(
    Stream<String?> search, {
    Street? ofStreet,
  }) => _listControllerOf(
    _areas,
    search,
    where: [
      if (ofStreet != null)
        Filter(
          AreaFields().streets.redirectTo(StreetFields().id),
          PrimitiveOperator.eq,
          ofStreet.id,
        ),
    ],
  );

  Future<District> createDistrictNamed(String name) => _districts.createObject(
    newObject: District(id: const Uuid().v4(), name: name),
  );

  ViewableObjectListController<T> _listControllerOf<T extends ViewableWithID>(
    StreamableDAO<T> dao,
    Stream<String?> search, {
    List<Filter> where = const [],
  }) => ViewableObjectListController<T>(
    objectsPaginatableStream: dao.streamAll(
      searchQuery: search,
      where: Stream.value(where),
    ),
  );
}
