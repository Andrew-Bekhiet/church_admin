import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/data_entry/domain/models/area.dart';
import 'package:church_admin/src/features/data_entry/domain/models/class.dart';
import 'package:church_admin/src/features/data_entry/domain/models/family.dart';
import 'package:church_admin/src/features/data_entry/domain/models/group.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:church_admin/src/features/data_entry/domain/models/service.dart';
import 'package:church_admin/src/features/data_entry/domain/models/store.dart';
import 'package:church_admin/src/features/data_entry/domain/models/street.dart';
import 'package:church_admin/src/features/data_entry/domain/models/viewable_with_id.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';

enum AnalyticsEntityType {
  person(key: 'person', idProperty: 'person_id'),
  family(key: 'family', idProperty: 'family_id'),
  area(key: 'area', idProperty: 'area_id'),
  street(key: 'street', idProperty: 'street_id'),
  store(key: 'store', idProperty: 'store_id'),
  service(key: 'service', idProperty: 'service_id'),
  group(key: 'group', idProperty: 'group_id'),
  class$(key: 'class', idProperty: 'class_id'),
  user(key: 'user', idProperty: 'user_id');

  static AnalyticsEntityType? of(Object? entity) => switch (entity) {
    Person() => person,
    Family() => family,
    Area() => area,
    Street() => street,
    Store() => store,
    Service() => service,
    Group() => group,
    Class() => class$,
    User() => user,
    _ => null,
  };

  static Json propertiesOf(Object? entity) => switch ((of(entity), entity)) {
    (final type?, final ViewableWithID entity) => {
      'entity_type': type.key,
      type.idProperty: entity.id,
    },
    _ => const {},
  };

  final String key;
  final String idProperty;

  const AnalyticsEntityType({required this.key, required this.idProperty});
}
