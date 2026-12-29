import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/persons_dao.dart';
import 'package:church_admin/src/features/data_entry/domain/models/class.dart';
import 'package:church_admin/src/features/data_entry/domain/models/i_image.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:church_admin/src/features/data_entry/domain/models/service.dart';
import 'package:church_admin/src/features/data_entry/presentation/screens/view_object_details/view_person.dart';
import 'package:church_admin/src/features/settings/domain/theme_choice.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_config.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_profile.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_profile_role.dart';
import 'package:church_admin/src/features/user_management/data/models/permissions_set.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../fakes/fake_feature_flags_repo.dart';
import '../../../../fakes/fake_logging_service.dart';
import '../../../../fakes/mock_auth_bloc.dart';
import '../../../../fakes/mock_database_service.dart';
import '../../../../fakes/mock_image_url_cache_service.dart';
import '../../../../fakes/mock_user_preferences_service.dart';
import '../../../../fakes/mock_viewable_object_service.dart';
import '../../../../fakes/recording_analytics_provider.dart';
import '../../../../material_ui_test_app.dart';
import '../../../../utils.dart';

class MockPersonsDAO extends Mock implements PersonsDAO {}

class MockSpiritualNotebookBootstrapCubit
    extends MockCubit<SpiritualNotebookBootstrapState>
    implements SpiritualNotebookBootstrapCubit {}

void main() {
  const service = Service(id: 'service-1', name: 'ابتدائي');
  final person = Person(
    id: 'person-1',
    name: 'مينا عادل',
    classes: [Class(id: 'class-1', name: 'رابعة', serviceId: service.id)],
  );
  const profile = CoreProfile(
    id: 'profile-1',
    displayName: 'خادم',
    stage: 'servant',
    role: CoreProfileRole.self,
    programId: 'program-1',
    features: {},
    pinProtected: false,
  );

  late MockAuthBloc authBloc;
  late MockPersonsDAO persons;
  late MockSpiritualNotebookBootstrapCubit bootstrap;
  late FakeFeatureFlagsRepo featureFlags;
  late bool bootstrapBuilt;

  setUpAll(() => registerFallbackValue(Person(id: '', name: '')));

  setUp(() {
    authBloc = MockAuthBloc();
    persons = MockPersonsDAO();
    bootstrap = MockSpiritualNotebookBootstrapCubit();
    featureFlags = FakeFeatureFlagsRepo(
      enableSpiritualNotebookSupervision: true,
    );
    bootstrapBuilt = false;
    final database = MockDatabaseService();
    when(() => database.persons).thenReturn(persons);
    final preferences = MockUserPreferencesService();
    when(() => preferences.themeChoice).thenReturn(ThemeChoice.light);
    when(() => preferences.greatFeastTheme).thenReturn(false);
    final viewableObjects = MockViewableObjectService();
    when(
      () => viewableObjects.getDefaultIconFor<IImage>(any()),
    ).thenReturn(Symbols.person);
    when(() => authBloc.currentUserData).thenReturn(
      const User(
        uid: 'viewer-id',
        name: 'خادم',
        permissions: PermissionsSet.fromSet({UserPermission.approved}),
      ),
    );
    when(
      () => persons.streamSingleById(
        id: person.id,
        servicesLimit: any(named: 'servicesLimit'),
        classesLimit: any(named: 'classesLimit'),
        groupsLimit: any(named: 'groupsLimit'),
      ),
    ).thenAnswer((_) => Stream.value(person));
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
      coreApiConfigProvider.overrideWithValue(
        CoreApiConfig(baseUri: Uri.parse('https://core.example.org')),
      ),
      featureFlagsRepoProvider.overrideWith((ref) => featureFlags),
      spiritualNotebookBootstrapCubitProvider.overrideWith((ref) {
        bootstrapBuilt = true;

        return bootstrap;
      }),
    ]);
  });
  tearDown(defaultTearDown);

  Future<void> pumpPerson(WidgetTester tester) async {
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
    await tester.pumpAndSettle();
  }

  testWidgets('a person in one of the classes the servant follows has the '
      'notebook button', (tester) async {
    whenListen(
      bootstrap,
      const Stream<SpiritualNotebookBootstrapState>.empty(),
      initialState: const SpiritualNotebookBootstrapLoaded(
        profile: profile,
        cohorts: [
          CoreCohort(
            id: 'core-class-1',
            ref: 'cls:class-1',
            name: 'رابعة',
            kind: CoreCohortKind.classCohort,
            deleted: false,
          ),
        ],
      ),
    );

    await pumpPerson(tester);

    expect(find.byKey(ViewPersonKeys.spiritualNotebookButton), findsOneWidget);
  });

  testWidgets('a person outside the cohorts the servant follows has no '
      'notebook button', (tester) async {
    whenListen(
      bootstrap,
      const Stream<SpiritualNotebookBootstrapState>.empty(),
      initialState: const SpiritualNotebookBootstrapLoaded(
        profile: profile,
        cohorts: [
          CoreCohort(
            id: 'core-class-2',
            ref: 'cls:class-2',
            name: 'خامسة',
            kind: CoreCohortKind.classCohort,
            deleted: false,
          ),
        ],
      ),
    );

    await pumpPerson(tester);

    expect(find.byKey(ViewPersonKeys.spiritualNotebookButton), findsNothing);
  });

  testWidgets('before the cohorts are loaded, a servant with no grant on the '
      "person's service has no notebook button", (tester) async {
    whenListen(
      bootstrap,
      const Stream<SpiritualNotebookBootstrapState>.empty(),
      initialState: const SpiritualNotebookBootstrapInitial(),
    );

    await pumpPerson(tester);

    expect(find.byKey(ViewPersonKeys.spiritualNotebookButton), findsNothing);
  });

  testWidgets('while follow-up is off, a person in a followed class has no '
      'notebook button and nothing of the notebook is read', (tester) async {
    featureFlags = FakeFeatureFlagsRepo();
    whenListen(
      bootstrap,
      const Stream<SpiritualNotebookBootstrapState>.empty(),
      initialState: const SpiritualNotebookBootstrapLoaded(
        profile: profile,
        cohorts: [
          CoreCohort(
            id: 'core-class-1',
            ref: 'cls:class-1',
            name: 'رابعة',
            kind: CoreCohortKind.classCohort,
            deleted: false,
          ),
        ],
      ),
    );

    await pumpPerson(tester);

    expect(find.byKey(ViewPersonKeys.spiritualNotebookButton), findsNothing);
    expect(bootstrapBuilt, isFalse);
  });
}
