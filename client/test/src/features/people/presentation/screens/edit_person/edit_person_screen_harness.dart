import 'dart:async';

import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream.dart';
import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream_response.dart';
import 'package:church_admin/src/core/domain/entity/viewable_with_id.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/metadata/colleges_dao.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/metadata/disciplines_dao.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/metadata/districts_dao.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/metadata/hobbies_dao.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/metadata/person_types_dao.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/metadata/qualifications_dao.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/metadata/study_years_dao.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/metadata_dao.dart';
import 'package:church_admin/src/core/services/functions_service.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/services/theming_service.dart';
import 'package:church_admin/src/core/widgets/confirmation_dialog.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/field_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/filter.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/order_by.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/i_image.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/object_image_info.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/viewable_object_widget.dart';
import 'package:church_admin/src/features/meetings/domain/models/study_year.dart';
import 'package:church_admin/src/features/people/domain/models/college.dart';
import 'package:church_admin/src/features/people/domain/models/discipline.dart';
import 'package:church_admin/src/features/people/domain/models/hobby.dart';
import 'package:church_admin/src/features/people/domain/models/qualification.dart';
import 'package:church_admin/src/features/people/domain/person_edit/person_edit_intent.dart';
import 'package:church_admin/src/features/people/presentation/screens/edit_person/edit_person_save_button.dart';
import 'package:church_admin/src/features/settings/domain/theme_choice.dart';
import 'package:church_admin/src/features/user_management/data/models/permissions_set.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaisel/kaisel.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../../fakes/fake_areas_dao.dart';
import '../../../../../fakes/fake_colleges_dao.dart';
import '../../../../../fakes/fake_disciplines_dao.dart';
import '../../../../../fakes/fake_districts_dao.dart';
import '../../../../../fakes/fake_feature_flags_repo.dart';
import '../../../../../fakes/fake_geocoder.dart';
import '../../../../../fakes/fake_logging_service.dart';
import '../../../../../fakes/fake_person_types_dao.dart';
import '../../../../../fakes/fake_persons_dao.dart';
import '../../../../../fakes/fake_photo_uploader.dart';
import '../../../../../fakes/fake_qualifications_dao.dart';
import '../../../../../fakes/fake_services_dao.dart';
import '../../../../../fakes/fake_streets_dao.dart';
import '../../../../../fakes/fake_study_years_dao.dart';
import '../../../../../fakes/in_memory_families_dao.dart';
import '../../../../../fakes/mock_auth_bloc.dart';
import '../../../../../fakes/mock_database_service.dart';
import '../../../../../fakes/mock_image_url_cache_service.dart';
import '../../../../../fakes/mock_user_preferences_service.dart';
import '../../../../../fakes/mock_viewable_object_service.dart';
import '../../../../../shown_texts.dart';
import '../../../../../test_provider_scope.dart';

class FakeHobbiesDAO extends Fake implements HobbiesDAO {
  List<Hobby> hobbies = const [];

  @override
  PaginatableStreamBase<Hobby> streamAll({
    Stream<String?>? searchQuery,
    Stream<List<Filter>>? where,
    Stream<List<OrderBy>>? orderBy,
    Stream<FieldMetadata?>? secondLineField,
  }) => PaginatableStream.simple(
    factory: (_) => Stream.value(PaginatableStreamResponse(data: hobbies)),
  );
}

class FakeMetadataDAO extends MetadataDAO {
  final FakePersonTypesDAO fakePersonTypes;
  final FakeHobbiesDAO fakeHobbies;
  final FakeDistrictsDAO fakeDistricts;
  final FakeStudyYearsDAO fakeStudyYears;
  final FakeQualificationsDAO fakeQualifications;
  final FakeCollegesDAO fakeColleges;
  final FakeDisciplinesDAO fakeDisciplines;

  FakeMetadataDAO({
    required super.db,
    required this.fakePersonTypes,
    required this.fakeHobbies,
    required this.fakeDistricts,
    required this.fakeStudyYears,
    required this.fakeQualifications,
    required this.fakeColleges,
    required this.fakeDisciplines,
  });

  @override
  PersonTypesDAO get personTypes => fakePersonTypes;

  @override
  HobbiesDAO get hobbies => fakeHobbies;

  @override
  DistrictsDAO get districts => fakeDistricts;

  @override
  StudyYearsDAO get studyYears => fakeStudyYears;

  @override
  QualificationsDAO get qualifications => fakeQualifications;

  @override
  CollegesDAO get colleges => fakeColleges;

  @override
  DisciplinesDAO get disciplines => fakeDisciplines;
}

class FakeFunctionsService extends Fake implements FunctionsService {
  final List<({String table, String id})> deletedPhotos = [];

  @override
  Future<void> deletePhoto(String table, String id) async =>
      deletedPhotos.add((table: table, id: id));
}

class EditPersonScreenHarness {
  static const String discardDialogTitle = 'هل تريد تجاهل التغييرات؟';
  static const User userWhoWritesEverything = User(
    uid: 'user-id',
    name: 'مستخدم',
    permissions: PermissionsSet.fromSet({UserPermission.writeAllData}),
  );

  final FakePersonsDAO persons = FakePersonsDAO();
  final InMemoryFamiliesDAO families = InMemoryFamiliesDAO();
  final FakePersonTypesDAO personTypes = FakePersonTypesDAO();
  final FakeHobbiesDAO hobbies = FakeHobbiesDAO();
  final FakeStudyYearsDAO studyYears;
  final FakeQualificationsDAO qualifications;
  final FakeCollegesDAO colleges;
  final FakeDisciplinesDAO disciplines;
  final FakePhotoUploader photos = FakePhotoUploader();
  final FakeLoggingService logging = FakeLoggingService();
  final FakeFunctionsService functions = FakeFunctionsService();
  final FakeStreetsDAO streets = FakeStreetsDAO();
  final FakeAreasDAO areas = FakeAreasDAO();
  final FakeServicesDAO services = FakeServicesDAO();

  User? currentUser = userWhoWritesEverything;
  bool enablePersonNationalId = false;

  EditPersonScreenHarness({
    List<StudyYear> studyYears = const [],
    List<Qualification> qualifications = const [],
    List<College> colleges = const [],
    List<Discipline> disciplines = const [],
  }) : studyYears = FakeStudyYearsDAO(studyYears: studyYears),
       qualifications = FakeQualificationsDAO(qualifications: qualifications),
       colleges = FakeCollegesDAO(colleges: colleges),
       disciplines = FakeDisciplinesDAO(disciplines: disciplines);

  void install() {
    final authBloc = MockAuthBloc();
    when(() => authBloc.currentUserData).thenReturn(currentUser);

    final databaseService = MockDatabaseService();
    when(() => databaseService.persons).thenReturn(persons);
    when(() => databaseService.families).thenReturn(families);
    when(() => databaseService.areas).thenReturn(areas);
    when(() => databaseService.streets).thenReturn(streets);
    when(() => databaseService.services).thenReturn(services);
    when(() => databaseService.metadata).thenReturn(
      FakeMetadataDAO(
        db: databaseService,
        fakePersonTypes: personTypes,
        fakeHobbies: hobbies,
        fakeDistricts: FakeDistrictsDAO(),
        fakeStudyYears: studyYears,
        fakeQualifications: qualifications,
        fakeColleges: colleges,
        fakeDisciplines: disciplines,
      ),
    );

    registerFallbackValue(
      const ObjectImageInfo('persons', 'fallback'),
    );
    final imageUrls = MockImageUrlCacheService();
    when(
      () => imageUrls.getImageUrl(any()),
    ).thenAnswer((_) => Completer<String>().future);

    final preferences = MockUserPreferencesService();
    when(() => preferences.themeChoice).thenReturn(ThemeChoice.light);
    when(() => preferences.greatFeastTheme).thenReturn(false);

    final viewableObjects = MockViewableObjectService();
    when(
      () => viewableObjects.getDefaultIconFor<IImage>(any()),
    ).thenReturn(Symbols.person);

    initGlobalProviderContainer([
      authBlocProvider.overrideWithValue(authBloc),
      featureFlagsRepoProvider.overrideWithValue(
        FakeFeatureFlagsRepo(enablePersonNationalId: enablePersonNationalId),
      ),
      databaseServiceProvider.overrideWithValue(databaseService),
      imageUrlCacheServiceProvider.overrideWithValue(imageUrls),
      userPreferencesServiceProvider.overrideWithValue(preferences),
      viewableObjectServiceProvider.overrideWithValue(viewableObjects),
      loggingServiceProvider.overrideWithValue(logging),
      geocoderProvider.overrideWithValue(FakeGeocoder()),
      functionsServiceProvider.overrideWithValue(functions),
    ]);
  }

  Future<void> open(
    WidgetTester tester,
    PersonEditIntent intent, {
    bool membershipsLoaded = true,
    bool withPageBelow = false,
    bool scrollPastPhoto = true,
  }) async {
    if (membershipsLoaded) persons.respondWithSavedMemberships(null);

    final editRoute = EditPersonRoute(intent: intent);
    Widget openButtonPage(BuildContext context) => Scaffold(
      body: TextButton(
        onPressed: () => unawaited(editRoute.push(context)),
        child: const Text('open', key: EditPersonScreenHarnessKeys.openButton),
      ),
    );

    final router = KaiselRouterConfig<AppRoute>(
      initial: const HomeScreenRoute(),
      builder: (context, route) => switch (route) {
        ViewPersonRoute(:final id) => Text(
          'viewing $id',
          key: EditPersonScreenHarnessKeys.viewedPerson,
        ),
        HomeScreenRoute() || SettingsRoute() => openButtonPage(context),
        _ => route.build(context),
      },
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      TestProviderScope(
        child: TranslationProvider(
          child: MaterialApp.router(
            routerConfig: router,
            locale: const Locale('ar', 'EG'),
            supportedLocales: const [Locale('ar', 'EG')],
            localizationsDelegates: const [
              ...GlobalMaterialLocalizations.delegates,
            ],
            theme: ThemingService.getDefault(
              isDark: false,
              greatFeastTheme: false,
            ),
          ),
        ),
      ),
    );
    if (withPageBelow) {
      unawaited(router.router.push(const SettingsRoute()));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.byKey(EditPersonScreenHarnessKeys.openButton));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    if (membershipsLoaded) await tester.pumpAndSettle();
    if (scrollPastPhoto) {
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -700));
      await tester.pump();
    }
  }

  Future<void> scrollTo(WidgetTester tester, Finder finder) async {
    final scrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(finder, 100, scrollable: scrollable);
    final viewportCenter = tester.getCenter(scrollable).dy;
    for (var attempt = 0; attempt < 20; attempt++) {
      final distance = tester.getCenter(finder.first).dy - viewportCenter;
      if (distance.abs() < 100) break;

      await tester.drag(scrollable, Offset(0, -distance.clamp(-300.0, 300.0)));
      await tester.pumpAndSettle();
    }
  }

  Future<void> openPicker(WidgetTester tester, Finder field) async {
    await scrollTo(tester, field);
    await tester.tap(field);
    await tester.pumpAndSettle();
  }

  Finder optionFor(ViewableWithID object) => find.byWidgetPredicate(
    (widget) => switch (widget) {
      ViewableObjectWidget(object: ViewableWithID(:final id)) =>
        id == object.id,
      _ => false,
    },
  );

  Future<void> chooseFrom(
    WidgetTester tester,
    Finder field,
    ViewableWithID option,
  ) async {
    await openPicker(tester, field);
    await tester.tap(optionFor(option));
    await tester.pumpAndSettle();
  }

  void expectDiscardDialogShown(WidgetTester tester) => expect(
    tester.textIn(find.byKey(ConfirmationDialogKeys.title)),
    discardDialogTitle,
  );

  Future<void> pressBack(WidgetTester tester) async {
    await tester.pump();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
  }

  Future<void> tapSave(WidgetTester tester) async {
    await tester.tap(find.byKey(EditPersonSaveButtonKeys.saveButton));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }
}

abstract final class EditPersonScreenHarnessKeys extends WidgetKeys {
  static const Key openButton = ValueKey((
    EditPersonScreenHarnessKeys,
    #openButton,
  ));
  static const Key earlierMessage = ValueKey((
    EditPersonScreenHarnessKeys,
    #earlierMessage,
  ));
  static const Key viewedPerson = ValueKey((
    EditPersonScreenHarnessKeys,
    #viewedPerson,
  ));
}
