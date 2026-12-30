import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/invitations_dao.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/user_permissions_dao.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/users_dao.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_state.dart';
import 'package:church_admin/src/features/auth/domain/models/auth_user.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/i_image.dart';
import 'package:church_admin/src/features/families/domain/models/family.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:church_admin/src/features/meetings/domain/models/study_year.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:church_admin/src/features/user_management/data/models/admin_on_data.dart';
import 'package:church_admin/src/features/user_management/data/models/permissions_set.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission.dart';
import 'package:church_admin/src/features/user_management/domain/user_edit_intent.dart';
import 'package:church_admin/src/features/user_management/presentation/screens/edit_user_screen.dart';
import 'package:church_admin/src/features/user_management/presentation/widgets/admin_scope_action_buttons.dart';
import 'package:church_admin/src/features/user_management/presentation/widgets/edit_user_admin_scope_widget.dart';
import 'package:church_admin/src/features/user_management/presentation/widgets/service_admin_scope_fields.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../fakes/fake_feature_flags_repo.dart';
import '../../../../fakes/fake_logging_service.dart';
import '../../../../fakes/mock_auth_bloc.dart';
import '../../../../fakes/mock_database_service.dart';
import '../../../../fakes/mock_image_url_cache_service.dart';
import '../../../../fakes/mock_viewable_object_service.dart';
import '../../../../fakes/recording_analytics_provider.dart';
import '../../../../material_ui_test_app.dart';
import '../../../../shown_texts.dart';
import '../../../../utils.dart';

class _MockUsersDAO extends Mock implements UsersDAO {}

class _MockUserPermissionsDAO extends Mock implements UserPermissionsDAO {}

class _MockInvitationsDAO extends Mock implements InvitationsDAO {}

void main() {
  const manager = User(
    uid: 'manager',
    name: 'مدير',
    permissions: PermissionsSet.fromSet({UserPermission.manageAllUsers}),
  );

  setUp(() {
    final authBloc = MockAuthBloc();
    whenListen(
      authBloc,
      const Stream<AuthState>.empty(),
      initialState: const AuthAuthenticated(
        authUser: AuthUser(
          uid: 'manager-auth-id',
          email: 'manager@example.com',
          emailVerified: true,
          idToken: 'token',
        ),
        userData: manager,
      ),
    );
    when(() => authBloc.currentUserData).thenReturn(manager);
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
        MaterialUiTestApp.withThemeAndLocale(
          child: EditUserScreen(intent: UpdateUser(user: servant)),
        ),
      );

  testWidgets('a servant who has a service both as a whole and by study year '
      'opens, and saving names the service to correct', (tester) async {
    await openFormOf(tester, servantOfAMix);
    expect(scopeCards, findsNWidgets(2));

    await tester.tap(find.byKey(EditUserScreenKeys.saveButton));
    await tester.pump();

    expect(
      tester.textIn(find.byKey(EditUserScreenKeys.errorMessage)),
      'لا يمكن الجمع بين أمانة على جميع السنوات الدراسية وأمانة على سنة '
      'محددة في نفس الخدمة. احذف إحداهما من: ${sundaySchool.name}',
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
      tester.textIn(find.byKey(ServiceAdminScopeFieldsKeys.studyYearLabel)),
      thirdPrimary.name,
    );
  });
}
