import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/advanced_search/application/advanced_queries_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/list_arrangement.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/order_by.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/photo_pick_outcome.dart';
import 'package:church_admin/src/features/families/domain/models/family.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:church_admin/src/features/people/domain/models/picker_object_type.dart';
import 'package:church_admin/src/features/places/domain/models/area.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart' show ImageSource;

void main() {
  final fields = PersonFields();
  final personType = AdvancedQueriesMetadata().person;

  final contracts = <({AnalyticsEvent event, String name, Json properties})>[
    (
      event: ListArrangementSave(
        personType,
        ListArrangement(
          orderBy: [
            OrderBy(field: fields.name, value: OrderByValue.desc),
            OrderBy(field: fields.birthdate),
          ],
          secondLineField: fields.birthdate,
        ),
      ),
      name: 'list:arrangement_save',
      properties: {
        'queryable_type': 'Person',
        'sort_field_count': 2,
        'sort_field': 'name',
        'sort_direction': 'desc',
        'has_second_line': true,
      },
    ),
    (
      event: ListArrangementSave(
        personType,
        const ListArrangement(orderBy: []),
      ),
      name: 'list:arrangement_save',
      properties: {
        'queryable_type': 'Person',
        'sort_field_count': 0,
        'has_second_line': false,
      },
    ),
    (
      event: ListMultiSelectOpen(const Family(id: 'family-1', name: 'عائلة')),
      name: 'list:multi_select_open',
      properties: {'entity_type': 'family'},
    ),
    (
      event: ListMultiSelectOpen('not an entity'),
      name: 'list:multi_select_open',
      properties: {},
    ),
    for (final (type, sent) in [
      (PickerObjectType.college, 'college'),
      (PickerObjectType.school, 'school'),
      (PickerObjectType.qualification, 'qualification'),
      (PickerObjectType.discipline, 'discipline'),
      (PickerObjectType.job, 'job'),
      (PickerObjectType.church, 'church'),
      (PickerObjectType.father, 'father'),
      (PickerObjectType.hobby, 'hobby'),
      (PickerObjectType.tag, 'tag'),
      (PickerObjectType.personType, 'personType'),
    ])
      (
        event: PickerCustomItemCreate(type),
        name: 'picker:custom_item_create',
        properties: {'picker_object_type': sent},
      ),
    (
      event: const PhotoPickAttempt(
        ImageSource.camera,
        PhotoPickOutcome.picked,
      ),
      name: 'photo:pick_attempt',
      properties: {'image_source': 'camera', 'outcome': 'picked'},
    ),
    (
      event: const PhotoPickAttempt(
        ImageSource.gallery,
        PhotoPickOutcome.cropCancelled,
      ),
      name: 'photo:pick_attempt',
      properties: {'image_source': 'gallery', 'outcome': 'cropCancelled'},
    ),
    (
      event: PhotoFullscreenOpen(const Area(id: 'area-1', name: 'شبرا')),
      name: 'photo:fullscreen_open',
      properties: {'entity_type': 'area', 'area_id': 'area-1'},
    ),
  ];

  for (final (:event, :name, :properties) in contracts) {
    test('$name sends ${properties.isEmpty ? 'nothing' : properties}', () {
      expect(event.name, name);
      expect(event.properties, properties);
    });
  }
}
