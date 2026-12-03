import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../fakes/fake_logging_service.dart';
import '../../../../fakes/mock_auth_bloc.dart';
import '../../../../fakes/mock_database_service.dart';
import '../../../../fakes/mock_image_url_cache_service.dart';
import '../../../../fakes/mock_user_preferences_service.dart';
import '../../../../fakes/mock_viewable_object_service.dart';
import '../../../../fakes/recording_analytics_provider.dart';
import '../../../../material_ui_test_app.dart';
import '../../../../utils.dart';

class _MockPersonsDAO extends Mock implements PersonsDAO {}

class _MockFingerprintIdsDAO extends Mock implements FingerprintIdsDAO {}

void main() {
  final editablePerson = Person(
    id: 'person-id',
    name: 'اسم المخدوم',
    userCanEdit: true,
  );
  final readOnlyPerson = Person(id: 'person-id', name: 'اسم المخدوم');

  late MockAuthBloc authBloc;
  late _MockPersonsDAO persons;
  late _MockFingerprintIdsDAO fingerprintIdsDao;

  setUpAll(() => registerFallbackValue(Person(id: '', name: '')));

  setUp(() {
    authBloc = MockAuthBloc();
    persons = _MockPersonsDAO();
    fingerprintIdsDao = _MockFingerprintIdsDAO();
    final database = MockDatabaseService();
    when(() => database.persons).thenReturn(persons);
    when(() => database.fingerprintIds).thenReturn(fingerprintIdsDao);
    final preferences = MockUserPreferencesService();
    when(() => preferences.themeChoice).thenReturn(ThemeChoice.light);
    when(() => preferences.greatFeastTheme).thenReturn(false);
    final viewableObjects = MockViewableObjectService();
    when(
      () => viewableObjects.getDefaultIconFor<IImage>(any()),
    ).thenReturn(Symbols.person);
    initGlobalProviderContainer([
      authBlocProvider.overrideWithValue(authBloc),
      databaseServiceProvider.overrideWithValue(database),
      userPreferencesServiceProvider.overrideWithValue(preferences),
      viewableObjectServiceProvider.overrideWithValue(viewableObjects),
      imageUrlCacheServiceProvider.overrideWithValue(
        MockImageUrlCacheService(),
      ),
      analyticsServiceProvider.overrideWithValue(
        AnalyticsService([RecordingAnalyticsProvider()], FakeLoggingService()),
      ),
    ]);
  });
  tearDown(defaultTearDown);

  Future<void> pumpPersonViewedBy(
    WidgetTester tester, {
    required Person person,
    required Set<UserPermission> viewerPermissions,
    required List<PersonFingerprintId> fingerprintIds,
    bool personFinishedLoading = true,
  }) async {
    when(
      () => fingerprintIdsDao.streamOfPerson(person.id),
    ).thenAnswer((_) => Stream.value(fingerprintIds));
    when(() => authBloc.currentUserData).thenReturn(
      User(
        uid: 'viewer-id',
        name: 'أمين الخدمة',
        permissions: PermissionsSet.fromSet(viewerPermissions),
      ),
    );
    final livePerson = StreamController<Person?>();
    if (personFinishedLoading) livePerson.add(person);
    addTearDown(livePerson.close);
    when(
      () => persons.streamSingleById(
        id: person.id,
        servicesLimit: any(named: 'servicesLimit'),
        classesLimit: any(named: 'classesLimit'),
        groupsLimit: any(named: 'groupsLimit'),
      ),
    ).thenAnswer((_) => livePerson.stream);
    tester.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialUiTestApp.withThemeAndLocale(
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: ViewPerson(personId: person.id, person: person),
        ),
      ),
    );
    if (personFinishedLoading) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump();
    }
  }

  testWidgets(
    'a fingerprint manager who can edit the person finds fingerprint attendance in the menu',
    (tester) async {
      await pumpPersonViewedBy(
        tester,
        person: editablePerson,
        viewerPermissions: {
          UserPermission.approved,
          UserPermission.manageFingerprintIds,
        },
        fingerprintIds: const [],
      );

      await tester.tap(find.byKey(PersonOverflowMenuKeys.self));
      await tester.pumpAndSettle();

      expect(
        find.byKey(
          PersonOverflowMenuKeys.itemFor(
            PersonOverflowAction.manageFingerprintIds,
          ),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'choosing fingerprint attendance opens the fingerprint numbers of the person',
    (tester) async {
      await pumpPersonViewedBy(
        tester,
        person: editablePerson,
        viewerPermissions: {
          UserPermission.approved,
          UserPermission.manageFingerprintIds,
        },
        fingerprintIds: const [],
      );
      await tester.tap(find.byKey(PersonOverflowMenuKeys.self));
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(
          PersonOverflowMenuKeys.itemFor(
            PersonOverflowAction.manageFingerprintIds,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(PersonFingerprintIdsSheetKeys.emptyNotice),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'a fingerprint manager who cannot edit the person gets no overflow menu',
    (tester) async {
      await pumpPersonViewedBy(
        tester,
        person: readOnlyPerson,
        viewerPermissions: {
          UserPermission.approved,
          UserPermission.manageFingerprintIds,
        },
        fingerprintIds: const [],
      );

      expect(find.byKey(PersonOverflowMenuKeys.self), findsNothing);
    },
  );

  testWidgets(
    'a fingerprint manager who may edit all data finds the overflow menu for a person not marked editable',
    (tester) async {
      await pumpPersonViewedBy(
        tester,
        person: readOnlyPerson,
        viewerPermissions: {
          UserPermission.approved,
          UserPermission.readAllData,
          UserPermission.writeAllData,
          UserPermission.manageFingerprintIds,
        },
        fingerprintIds: const [],
      );

      expect(find.byKey(PersonOverflowMenuKeys.self), findsOneWidget);
    },
  );

  testWidgets(
    'an editor without the fingerprint permission gets no overflow menu',
    (tester) async {
      await pumpPersonViewedBy(
        tester,
        person: editablePerson,
        viewerPermissions: {UserPermission.approved},
        fingerprintIds: const [],
      );

      expect(find.byKey(PersonOverflowMenuKeys.self), findsNothing);
    },
  );

  testWidgets(
    'the overflow menu sits to the right of the edit button so the edit button keeps its place',
    (tester) async {
      await pumpPersonViewedBy(
        tester,
        person: editablePerson,
        viewerPermissions: {
          UserPermission.approved,
          UserPermission.manageFingerprintIds,
        },
        fingerprintIds: const [],
      );

      expect(
        tester.getCenter(find.byKey(PersonOverflowMenuKeys.self)).dx,
        greaterThan(tester.getCenter(find.byKey(ViewPersonKeys.editButton)).dx),
      );
    },
  );

  testWidgets(
    'fingerprint numbers open before the person has finished loading',
    (tester) async {
      await pumpPersonViewedBy(
        tester,
        person: editablePerson,
        viewerPermissions: {
          UserPermission.approved,
          UserPermission.manageFingerprintIds,
        },
        fingerprintIds: const [],
        personFinishedLoading: false,
      );
      await tester.tap(find.byKey(PersonOverflowMenuKeys.self));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      await tester.tap(
        find.byKey(
          PersonOverflowMenuKeys.itemFor(
            PersonOverflowAction.manageFingerprintIds,
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(
        find.byKey(PersonFingerprintIdsSheetKeys.emptyNotice),
        findsOneWidget,
      );
    },
  );
}
