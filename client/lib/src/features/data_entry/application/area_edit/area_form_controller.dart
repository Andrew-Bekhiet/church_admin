import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/src/features/data_entry/domain/area_edit/area_edit_intent.dart';
import 'package:church_admin/src/features/data_entry/domain/models/area.dart';
import 'package:church_admin/src/features/entity_kit/application/object_edit/object_form_controller.dart';
import 'package:church_admin/src/features/entity_kit/application/object_edit/person_form_values.dart';
import 'package:church_admin/src/features/entity_kit/domain/object_edit/object_edit_error.dart';
import 'package:church_admin/src/features/maps/data/models/spatial.dart';
import 'package:uuid/uuid.dart' show Uuid;

class AreaFormController extends ObjectFormController<Area> {
  @override
  final Area? savedObject;

  late final bounds = AdvancedFieldController<Polygon?, ObjectEditError>(
    initialValue: initialDraft.bounds,
  );
  late final lastVisit = AdvancedFieldController<DateTime?, ObjectEditError>(
    initialValue: initialDraft.lastVisit?.time,
  );

  AreaFormController({
    required AreaEditIntent intent,
    required super.currentUserId,
  }) : savedObject = switch (intent) {
         UpdateArea(:final area) => area,
         CreateArea() => null,
       },
       super(
         initialDraft: switch (intent) {
           UpdateArea(:final area) => area,
           final CreateArea create => create.draftArea(const Uuid().v4()),
         },
         debugName: 'area',
       ) {
    registerFields([photo, name, bounds, lastVisit, color]);
  }

  @override
  Area toObject() => initialDraft.copyWith(
    name: PersonFormValues.text(initialDraft.name, name.fieldValue),
    bounds: bounds.fieldValue,
    lastVisit: recordedByMeIfDateChanged(lastVisit, initialDraft.lastVisit),
    color: color.fieldValue,
  );
}
