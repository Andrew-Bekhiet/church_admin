import 'package:church_admin/src/core/domain/entity/viewable.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/services/router/viewable_object_service.dart';
import 'package:church_admin/src/features/families/domain/models/family.dart';
import 'package:church_admin/src/features/history/data/models/last_recorded_by_info.dart';
import 'package:church_admin/src/features/meetings/domain/models/class.dart';
import 'package:church_admin/src/features/meetings/domain/models/group.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_audience.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:church_admin/src/features/meetings/domain/models/study_year.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:church_admin/src/features/places/domain/models/area.dart';
import 'package:church_admin/src/features/places/domain/models/store.dart';
import 'package:church_admin/src/features/places/domain/models/street.dart';
import 'package:church_admin/src/features/user_management/data/models/permissions_set.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission.dart';
import 'package:church_admin/src/features/user_management/data/models/user_type.dart';
import 'package:church_admin/src/features/user_management/domain/user_account_status.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaisel/kaisel.dart';

void main() {
  const service = Service(id: 'service-id', name: 'خدمة');
  const user = User(uid: 'user-id', name: 'خادم');
  final person = Person(id: 'person-id', name: 'مينا');
  const group = Group(id: 'group-id', name: 'مجموعة', service: service);
  final class$ = Class(
    id: 'class-id',
    name: 'فصل',
    service: service,
    studyYear: StudyYear(order: 1, name: 'أولى'),
  );
  const area = Area(id: 'area-id', name: 'منطقة');
  const street = Street(id: 'street-id', name: 'شارع');
  const family = Family(id: 'family-id', name: 'أسرة');
  const store = Store(id: 'store-id', name: 'محل');
  const meeting = Meeting(
    id: 'meeting-id',
    name: 'اجتماع',
    audience: MeetingAudience.personsAndServants,
    isArchived: false,
  );

  late KaiselRouter<AppRoute> router;
  late ViewableObjectService viewableObjects;

  setUp(() {
    router = KaiselRouter<AppRoute>(initial: const HomeScreenRoute());
    viewableObjects = ViewableObjectService(router: router);
  });

  tearDown(() => router.dispose());

  final cases = <(String, Viewable, AppRoute)>[
    ('a person', person, ViewPersonRoute(id: person.id, person: person)),
    (
      'a service',
      service,
      ViewServiceRoute(id: service.id, service: service),
    ),
    ('a group', group, ViewGroupRoute(id: group.id, group: group)),
    ('a class', class$, ViewClassRoute(id: class$.id, $class: class$)),
    ('an area', area, ViewAreaRoute(id: area.id, area: area)),
    ('a street', street, ViewStreetRoute(id: street.id, street: street)),
    ('a family', family, ViewFamilyRoute(id: family.id, family: family)),
    ('a store', store, ViewStoreRoute(id: store.id, store: store)),
    (
      'a meeting',
      meeting,
      ViewMeetingRoute(id: meeting.id, meeting: meeting),
    ),
    ('a user', user, ViewUserRoute(uid: user.uid, user: user)),
    (
      'a recorded-by entry',
      LastRecordedByInfo(recordedBy: user.uid, user: user),
      ViewUserRoute(uid: user.uid, user: user),
    ),
  ];

  for (final (description, object, expectedRoute) in cases) {
    test('tapping $description opens its page above the current one', () async {
      viewableObjects.onTap(object);
      await pumpEventQueue();

      expect(router.stack, [const HomeScreenRoute(), expectedRoute]);
    });
  }

  test('the permissions of an automated account read as an automated '
      'account', () {
    const bot = User(
      uid: 'bot-id',
      name: 'بصمة الحضور',
      userType: UserType.fingerprintBot,
    );

    expect(
      viewableObjects.getFormattedValue(bot, UserFields().permissionsRel),
      UserAccountStatus.automated.label,
    );
  });

  test('the permissions of a human user read as the permissions they '
      'hold', () {
    const servant = User(
      uid: 'servant-id',
      name: 'خادم',
      permissions: PermissionsSet.fromSet({
        UserPermission.approved,
        UserPermission.deleteData,
      }),
    );

    expect(
      viewableObjects.getFormattedValue(servant, UserFields().permissionsRel),
      servant.permissions.toHumanReadableString(),
    );
  });
}
