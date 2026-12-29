import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream.dart';
import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream_response.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/classes_dao.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/groups_dao.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/persons_dao.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/services_dao.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/services/router/viewable_object_service.dart';
import 'package:church_admin/src/features/meetings/domain/models/group.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_audience.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:church_admin/src/features/meetings/presentation/screens/view_object_details/view_group.dart';
import 'package:church_admin/src/features/meetings/presentation/screens/view_object_details/view_service.dart';
import 'package:church_admin/src/features/settings/application/user_preferences_service.dart';
import 'package:church_admin/src/features/user_management/data/models/permissions_set.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaisel/kaisel.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rxdart/rxdart.dart';

import '../../../../fakes/fake_box.dart';
import '../../../../fakes/fake_logging_service.dart';
import '../../../../fakes/mock_auth_bloc.dart';
import '../../../../fakes/mock_database_service.dart';
import '../../../../fakes/mock_image_url_cache_service.dart';
import '../../../../material_ui_test_app.dart';
import '../../../../utils.dart';

class _MockServicesDAO extends Mock implements ServicesDAO {}

class _MockGroupsDAO extends Mock implements GroupsDAO {}

class _MockClassesDAO extends Mock implements ClassesDAO {}

class _MockPersonsDAO extends Mock implements PersonsDAO {}

void main() {
  const meeting = Meeting(
    id: 'meeting-1',
    name: 'اجتماع ثانوي',
    audience: MeetingAudience.onlyPersons,
    isArchived: false,
  );
  const service = Service(
    id: 'service-1',
    name: 'ثانوي',
    defaultMeeting: meeting,
  );
  const group = Group(id: 'group-1', name: 'كشافة', defaultMeeting: meeting);
  const viewer = {UserPermission.readAllData};
  const recorder = {
    UserPermission.readAllData,
    UserPermission.recordAllAttendance,
  };

  late MockAuthBloc authBloc;

  void signInWith(Set<UserPermission> permissions) =>
      when(
        () => authBloc.currentUserData,
      ).thenReturn(
        User(
          uid: 'uid',
          name: 'خادم',
          permissions: PermissionsSet.fromSet(permissions),
        ),
      );

  setUp(() {
    authBloc = MockAuthBloc();
    final services = _MockServicesDAO();
    final groups = _MockGroupsDAO();
    final classes = _MockClassesDAO();
    final persons = _MockPersonsDAO();
    when(
      () => services.streamSingleById(id: service.id),
    ).thenAnswer((_) => NeverStream<Service?>().startWith(service));
    when(
      () => groups.streamSingleById(id: group.id),
    ).thenAnswer((_) => NeverStream<Group?>().startWith(group));

    when(
      () => groups.streamAll(
        where: any(named: 'where'),
        orderBy: any(named: 'orderBy'),
        secondLineField: any(named: 'secondLineField'),
      ),
    ).thenAnswer(
      (_) => PaginatableStream.simple(
        factory: (_) => Stream.value(const PaginatableStreamResponse(data: [])),
      ),
    );
    when(
      () => classes.streamAll(
        where: any(named: 'where'),
        orderBy: any(named: 'orderBy'),
        secondLineField: any(named: 'secondLineField'),
      ),
    ).thenAnswer(
      (_) => PaginatableStream.simple(
        factory: (_) => Stream.value(const PaginatableStreamResponse(data: [])),
      ),
    );
    when(
      () => persons.streamAll(
        where: any(named: 'where'),
        orderBy: any(named: 'orderBy'),
        secondLineField: any(named: 'secondLineField'),
      ),
    ).thenAnswer(
      (_) => PaginatableStream.simple(
        factory: (_) => Stream.value(const PaginatableStreamResponse(data: [])),
      ),
    );

    final database = MockDatabaseService();
    when(() => database.services).thenReturn(services);
    when(() => database.groups).thenReturn(groups);
    when(() => database.classes).thenReturn(classes);
    when(() => database.persons).thenReturn(persons);
    initGlobalProviderContainer([
      authBlocProvider.overrideWithValue(authBloc),
      databaseServiceProvider.overrideWithValue(database),
      userPreferencesServiceProvider.overrideWithValue(
        UserPreferencesService(
          box: FakeSyncKVStore(),
          databaseService: database,
          authBloc: authBloc,
          loggingService: FakeLoggingService(),
        ),
      ),
      viewableObjectServiceProvider.overrideWithValue(
        ViewableObjectService(
          router: KaiselRouter<AppRoute>(initial: const HomeScreenRoute()),
        ),
      ),
      imageUrlCacheServiceProvider.overrideWithValue(
        MockImageUrlCacheService(),
      ),
      loggingServiceProvider.overrideWithValue(FakeLoggingService()),
    ]);
    addTearDown(defaultTearDown);
  });

  Future<void> open(WidgetTester tester, Widget screen) async {
    tester.view
      ..physicalSize = const Size(390, 1600)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialUiTestApp.withThemeAndLocale(
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: screen,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  String? labelOf(WidgetTester tester, Key button) => tester
      .widget<Text>(
        find.descendant(of: find.byKey(button), matching: find.byType(Text)),
      )
      .data;

  for (final (screenName, screen, button) in [
    (
      'service',
      ViewService(serviceId: service.id, service: service),
      ViewServiceKeys.openRosterButton,
    ),
    (
      'group',
      ViewGroup(groupId: group.id, group: group),
      ViewGroupKeys.openRosterButton,
    ),
  ]) {
    testWidgets(
      'the $screenName page offers a servant without the recording right to '
      'view the attendance',
      (tester) async {
        signInWith(viewer);

        await open(tester, screen);

        expect(labelOf(tester, button), 'عرض الحضور لاجتماع ثانوي');
      },
    );

    testWidgets(
      'the $screenName page offers a servant with the recording right to '
      'record the attendance',
      (tester) async {
        signInWith(recorder);

        await open(tester, screen);

        expect(labelOf(tester, button), 'تسجيل الحضور لاجتماع ثانوي');
      },
    );
  }
}
