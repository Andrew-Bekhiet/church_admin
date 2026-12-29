import 'dart:async';

import 'package:church_admin/src/core/domain/entity/labeled_enum.dart';
import 'package:church_admin/src/core/domain/entity/viewable.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/utils/date_time_extensions.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/field_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/known_field_name.dart';
import 'package:church_admin/src/features/families/domain/models/family.dart';
import 'package:church_admin/src/features/history/data/models/last_recorded_by_info.dart';
import 'package:church_admin/src/features/meetings/domain/models/class.dart';
import 'package:church_admin/src/features/meetings/domain/models/group.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:church_admin/src/features/places/domain/models/area.dart';
import 'package:church_admin/src/features/places/domain/models/store.dart';
import 'package:church_admin/src/features/places/domain/models/street.dart';
import 'package:church_admin/src/features/user_management/data/models/permissions_set.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin/src/features/user_management/domain/user_account_status.dart';
import 'package:intl/intl.dart';
import 'package:kaisel/kaisel.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class ViewableObjectService {
  static const int _hexadecimalRadix = 16;

  final KaiselRouter<AppRoute> router;

  ViewableObjectService({required this.router});

  void onTap(Viewable object) {
    switch (object) {
      case final Person person:
        unawaited(
          router.push(
            ViewPersonRoute(
              id: object.id,
              person: person,
            ),
          ),
        );

      case final Service service:
        unawaited(
          router.push(
            ViewServiceRoute(
              id: object.id,
              service: service,
            ),
          ),
        );

      case final Group group:
        unawaited(
          router.push(
            ViewGroupRoute(
              id: object.id,
              group: group,
            ),
          ),
        );

      case final Class $class:
        unawaited(
          router.push(
            ViewClassRoute(
              id: object.id,
              $class: $class,
            ),
          ),
        );

      case final Area area:
        unawaited(
          router.push(
            ViewAreaRoute(
              id: object.id,
              area: area,
            ),
          ),
        );

      case final Street street:
        unawaited(
          router.push(
            ViewStreetRoute(
              id: object.id,
              street: street,
            ),
          ),
        );

      case final Family family:
        unawaited(
          router.push(
            ViewFamilyRoute(
              id: object.id,
              family: family,
            ),
          ),
        );

      case final Store store:
        unawaited(
          router.push(
            ViewStoreRoute(
              id: object.id,
              store: store,
            ),
          ),
        );

      case final Meeting meeting:
        unawaited(
          router.push(
            ViewMeetingRoute(
              id: object.id,
              meeting: meeting,
            ),
          ),
        );

      case final User user:
        unawaited(
          router.push(
            ViewUserRoute(
              uid: object.uid,
              user: user,
            ),
          ),
        );

      case LastRecordedByInfo _:
        if (object.user case final user?) {
          onTap(user);
        }
      default:
        throw UnimplementedError('Unexpected object:\n$object');
    }
  }

  String? getFormattedValue(Viewable object, FieldMetadata? field) {
    if (field == null) return null;

    final value = field.getValue(object);

    if (value == null ||
        KnownFieldName.name.isNameOf(field) && value == object.name) {
      return null;
    }

    switch (value) {
      case PermissionsSet() when object is User && object.userType.isAutomated:
        return UserAccountStatus.automated.label;

      case PermissionsSet(:final toHumanReadableString):
        return toHumanReadableString();

      case LabeledEnum(:final label):
        return label;

      case Viewable(:final name):
        return name;

      case final Color color:
        return '#${color.toARGB32().toRadixString(_hexadecimalRadix)}';

      case final DateTime dateTime:
        return '${dateTime.toDurationString(appendSince: false)}'
            '\t\t\t\t\u202D${DateFormat('yyyy/M/d').format(dateTime)}';

      case final bool? value:
        return value == null
            ? t.core.formattedValue.unknown
            : value
            ? t.core.formattedValue.yes
            : t.core.formattedValue.no;

      case final String value when KnownFieldName.birthday.isNameOf(field):
        return DateFormat(
          'd MMMM',
          'ar_EG',
        ).format(DateFormat('M-d').parse(value));
    }

    return value.toString();
  }

  IconData getDefaultIconFor<T extends Object>([T? imageObject]) {
    if (imageObject is Area || _isSubtype<T, Area>()) {
      return Symbols.pin_drop;
    } else if (imageObject is Street || _isSubtype<T, Street>()) {
      return Symbols.road;
    } else if (imageObject is Family || _isSubtype<T, Family>()) {
      return Symbols.diversity_1;
    } else if (imageObject is Store || _isSubtype<T, Store>()) {
      return Symbols.store;
    } else if (imageObject is Service || _isSubtype<T, Service>()) {
      return Symbols.volunteer_activism;
    } else if (imageObject is Class || _isSubtype<T, Class>()) {
      return Symbols.groups_2;
    } else if (imageObject is Group || _isSubtype<T, Group>()) {
      return Symbols.groups;
    } else if (imageObject is Person || _isSubtype<T, Person>()) {
      return Symbols.person;
    } else if (imageObject is Meeting || _isSubtype<T, Meeting>()) {
      return Symbols.productivity;
    } else if (imageObject is User || _isSubtype<T, User>()) {
      return Symbols.person;
    }

    return Symbols.image_not_supported;
  }

  bool _isSubtype<T, S>() => <T>[] is List<S>;
}
