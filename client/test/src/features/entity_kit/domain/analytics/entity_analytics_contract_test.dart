import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/analytics_entity_type.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/copied_entity_property.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/entity_relation.dart';
import 'package:church_admin/src/features/families/domain/models/family.dart';
import 'package:church_admin/src/features/meetings/domain/models/class.dart';
import 'package:church_admin/src/features/meetings/domain/models/group.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:church_admin/src/features/places/domain/models/area.dart';
import 'package:church_admin/src/features/places/domain/models/district.dart';
import 'package:church_admin/src/features/places/domain/models/store.dart';
import 'package:church_admin/src/features/places/domain/models/street.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final person = Person(id: 'person-1', name: 'مينا');
  const family = Family(id: 'family-1', name: 'عائلة');
  const area = Area(id: 'area-1', name: 'شبرا');
  const street = Street(id: 'street-1', name: 'النيل');
  const store = Store(id: 'store-1', name: 'مخزن');
  const service = Service(id: 'service-1', name: 'خدمة');
  const group = Group(id: 'group-1', name: 'مجموعة');
  const schoolClass = Class(id: 'class-1', name: 'فصل');
  const user = User(uid: 'user-1', name: 'خادم');

  final contracts = <({AnalyticsEvent event, String name, Json properties})>[
    (
      event: const EntityPropertyCopy(CopiedEntityProperty.address),
      name: 'entity:property_copy',
      properties: {'copied_property': 'address'},
    ),
    (
      event: const EntityPropertyCopy(CopiedEntityProperty.notes),
      name: 'entity:property_copy',
      properties: {'copied_property': 'notes'},
    ),
    (
      event: EntityMapShow(person),
      name: 'entity:map_show',
      properties: {'entity_type': 'person', 'person_id': person.id},
    ),
    (
      event: EntityMapShow(family),
      name: 'entity:map_show',
      properties: {'entity_type': 'family', 'family_id': family.id},
    ),
    (
      event: EntityMapShow(area),
      name: 'entity:map_show',
      properties: {'entity_type': 'area', 'area_id': area.id},
    ),
    (
      event: EntityMapShow(street),
      name: 'entity:map_show',
      properties: {'entity_type': 'street', 'street_id': street.id},
    ),
    (
      event: EntityMapShow(store),
      name: 'entity:map_show',
      properties: {'entity_type': 'store', 'store_id': store.id},
    ),
    (
      event: EntityAttendanceRecordOpen(service),
      name: 'entity:attendance_record_open',
      properties: {'entity_type': 'service', 'service_id': service.id},
    ),
    (
      event: EntityAttendanceRecordOpen(group),
      name: 'entity:attendance_record_open',
      properties: {'entity_type': 'group', 'group_id': group.id},
    ),
    (
      event: EntityMeetingsListOpen(service, isArchived: true),
      name: 'entity:meetings_list_open',
      properties: {
        'entity_type': 'service',
        'service_id': service.id,
        'is_archived': true,
      },
    ),
    (
      event: EntityStatisticsOpen(schoolClass),
      name: 'entity:statistics_open',
      properties: {'entity_type': 'class', 'class_id': schoolClass.id},
    ),
    (
      event: EntityStatisticsOpen(user),
      name: 'entity:statistics_open',
      properties: {'entity_type': 'user', 'user_id': user.uid},
    ),
    (
      event: EntityStatisticsOpen(const District(id: 'district-1', name: 'حي')),
      name: 'entity:statistics_open',
      properties: {},
    ),
    (
      event: EntityRelatedCreateTap(
        family,
        AnalyticsEntityType.person,
        relation: EntityRelation.member,
      ),
      name: 'entity:related_create_tap',
      properties: {
        'entity_type': 'family',
        'family_id': family.id,
        'related_entity_type': 'person',
        'relation': 'member',
      },
    ),
    (
      event: EntityRelatedCreateTap.unlinkedStore(area),
      name: 'entity:related_create_tap',
      properties: {
        'entity_type': 'area',
        'area_id': area.id,
        'related_entity_type': 'store',
        'relation': 'unlinked',
      },
    ),
  ];

  for (final (:event, :name, :properties) in contracts) {
    test('$name sends ${properties.isEmpty ? 'nothing' : properties}', () {
      expect(event.name, name);
      expect(event.properties, properties);
    });
  }
}
