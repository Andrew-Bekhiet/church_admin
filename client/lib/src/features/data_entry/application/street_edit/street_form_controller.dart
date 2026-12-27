import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/areas_dao.dart';
import 'package:church_admin/src/features/data_entry/application/object_edit/object_form_controller.dart';
import 'package:church_admin/src/features/data_entry/application/person_edit/person_form_values.dart';
import 'package:church_admin/src/features/data_entry/domain/models/area.dart';
import 'package:church_admin/src/features/data_entry/domain/models/street.dart';
import 'package:church_admin/src/features/data_entry/domain/object_edit/object_edit_error.dart';
import 'package:church_admin/src/features/data_entry/domain/street_edit/street_edit_intent.dart';
import 'package:church_admin/src/features/data_entry/presentation/viewable_object_list_controller.dart';
import 'package:church_admin/src/features/maps/data/models/spatial.dart';
import 'package:uuid/uuid.dart' show Uuid;

class StreetFormController extends ObjectFormController<Street> {
  @override
  final Street? savedObject;

  final AreasDAO _areasDAO;

  late final line = AdvancedFieldController<Line?, ObjectEditError>(
    initialValue: initialDraft.line,
  );
  late final areas = AdvancedFieldController<Set<Area>, ObjectEditError>(
    initialValue: initialDraft.areas?.toSet() ?? const {},
    validator: (areas) => areas.isEmpty ? ObjectEditError.areaRequired : null,
  );
  late final lastVisit = AdvancedFieldController<DateTime?, ObjectEditError>(
    initialValue: initialDraft.lastVisit?.time,
  );

  StreetFormController({
    required StreetEditIntent intent,
    required this._areasDAO,
    required super.currentUserId,
  }) : savedObject = switch (intent) {
         UpdateStreet(:final street) => street,
         CreateStreet() => null,
       },
       super(
         initialDraft: switch (intent) {
           UpdateStreet(:final street) => street,
           final CreateStreet create => create.draftStreet(const Uuid().v4()),
         },
         debugName: 'street',
       ) {
    registerFields([photo, name, line, areas, lastVisit, color]);
  }

  ViewableObjectListController<Area> areasMatching(Stream<String?> search) =>
      ViewableObjectListController(
        objectsPaginatableStream: _areasDAO.streamAll(searchQuery: search),
      );

  @override
  Street toObject() => initialDraft.copyWith(
    name: PersonFormValues.text(initialDraft.name, name.fieldValue),
    line: line.fieldValue,
    areas: PersonFormValues.listOf(initialDraft.areas, areas.fieldValue),
    lastVisit: recordedByMeIfDateChanged(lastVisit, initialDraft.lastVisit),
    color: color.fieldValue,
  );
}
