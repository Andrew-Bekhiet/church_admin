import 'package:church_admin/church_admin.dart';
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
      ViewServiceKeys.recordAttendanceButton,
    ),
    (
      'group',
      ViewGroup(groupId: group.id, group: group),
      ViewGroupKeys.recordAttendanceButton,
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
