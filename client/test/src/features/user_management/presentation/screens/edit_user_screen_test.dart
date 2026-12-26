import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../fakes/fake_feature_flags_repo.dart';
import '../../../../fakes/fake_logging_service.dart';
import '../../../../fakes/mock_auth_bloc.dart';
import '../../../../fakes/mock_database_service.dart';
import '../../../../fakes/mock_image_url_cache_service.dart';
import '../../../../fakes/mock_viewable_object_service.dart';
import '../../../../fakes/recording_analytics_provider.dart';
import '../../../../utils.dart';

class _MockUsersDAO extends Mock implements UsersDAO {}

class _MockUserPermissionsDAO extends Mock implements UserPermissionsDAO {}

class _MockInvitationsDAO extends Mock implements InvitationsDAO {}

void main() {
  setUp(() {
    final authBloc = MockAuthBloc();
    when(() => authBloc.currentUserData).thenReturn(
      const User(
        uid: 'manager',
        name: 'مدير',
        permissions: PermissionsSet.fromSet({UserPermission.manageAllUsers}),
      ),
    );
    final database = MockDatabaseService();
    when(() => database.users).thenReturn(_MockUsersDAO());
    when(() => database.userPermissions).thenReturn(_MockUserPermissionsDAO());
    when(() => database.invitations).thenReturn(_MockInvitationsDAO());
    final viewableObjects = MockViewableObjectService();
    when(
      () => viewableObjects.getDefaultIconFor<IImage>(any()),
    ).thenReturn(Symbols.groups);
    when(
      viewableObjects.getDefaultIconFor<Family>,
    ).thenReturn(Symbols.diversity_1);

    initGlobalProviderContainer([
      authBlocProvider.overrideWithValue(authBloc),
      analyticsServiceProvider.overrideWithValue(
        AnalyticsService([RecordingAnalyticsProvider()], FakeLoggingService()),
      ),
      databaseServiceProvider.overrideWithValue(database),
      featureFlagsRepoProvider.overrideWithValue(FakeFeatureFlagsRepo()),
      imageUrlCacheServiceProvider.overrideWithValue(
        MockImageUrlCacheService(),
      ),
      viewableObjectServiceProvider.overrideWithValue(viewableObjects),
      loggingServiceProvider.overrideWithValue(FakeLoggingService()),
    ]);
  });
  tearDown(defaultTearDown);

  const sundaySchool = Service(id: 's1', name: 'مدارس الأحد');
  final thirdPrimary = StudyYear(order: 3, name: 'ثالثة ابتدائي');
  final servantOfAMix = User(
    uid: 'u1',
    name: 'مينا',
    authId: 'auth-1',
    person: Person(id: 'p1', name: 'مينا'),
    adminOn: [
      const AdminOnData(permissionId: 'whole', service: sundaySchool),
      AdminOnData(
        permissionId: 'third',
        service: sundaySchool,
        serviceStudyYearData: thirdPrimary,
      ),
    ],
  );
  final scopeCards = find.byKey(
    EditUserAdminScopeWidgetKeys.scope(sundaySchool.id),
    skipOffstage: false,
  );

  Future<void> openFormOf(WidgetTester tester, User servant) =>
      tester.pumpWidget(
        MaterialApp(
          locale: const Locale('ar', 'EG'),
          supportedLocales: const [Locale('ar', 'EG')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: ThemingService.getDefault(
            isDarkOverride: false,
            greatFeastThemeOverride: false,
          ),
          home: EditUserScreen(intent: UpdateUser(user: servant)),
        ),
      );

  testWidgets('a servant who has a service both as a whole and by study year '
      'opens, and saving names the service to correct', (tester) async {
    await openFormOf(tester, servantOfAMix);
    expect(scopeCards, findsNWidgets(2));

    await tester.tap(find.byKey(EditUserScreenKeys.saveButton));
    await tester.pump();

    expect(
      tester.widget<Text>(find.byKey(EditUserScreenKeys.errorMessage)).data,
      contains(sundaySchool.name),
    );
  });

  testWidgets('removing the scope of a whole service leaves the card of the '
      'study year showing that study year', (tester) async {
    await openFormOf(tester, servantOfAMix);
    await tester.ensureVisible(scopeCards.first);
    await tester.tap(scopeCards.first);
    await tester.pumpAndSettle();

    final deleteButton = find.byKey(AdminScopeActionButtonsKeys.deleteButton);
    await tester.ensureVisible(deleteButton);
    await tester.tap(deleteButton);
    await tester.pumpAndSettle();

    expect(scopeCards, findsOne);
    expect(
      find.descendant(
        of: find.byType(ServiceAdminScopeFields),
        matching: find.text(thirdPrimary.name),
      ),
      findsOne,
    );
  });
}
