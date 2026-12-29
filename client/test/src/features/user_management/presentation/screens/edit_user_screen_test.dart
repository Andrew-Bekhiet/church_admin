import 'dart:async';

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
import 'package:church_admin/src/features/user_management/data/models/permissions_set.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission.dart';
import 'package:church_admin/src/features/user_management/domain/user_edit_intent.dart';
import 'package:church_admin/src/features/user_management/presentation/screens/edit_user_screen.dart';
import 'package:church_admin/src/features/user_management/presentation/widgets/edit_user_form.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../fakes/fake_feature_flags_repo.dart';
import '../../../../fakes/fake_logging_service.dart';
import '../../../../fakes/mock_auth_bloc.dart';
import '../../../../fakes/mock_database_service.dart';
import '../../../../fakes/recording_analytics_provider.dart';
import '../../../../material_ui_test_app.dart';
import '../../../../utils.dart';

class _MockUsersDAO extends Mock implements UsersDAO {}

class _MockUserPermissionsDAO extends Mock implements UserPermissionsDAO {}

class _MockInvitationsDAO extends Mock implements InvitationsDAO {}

void main() {
  final exportAttendance = find.byKey(
    EditUserFormKeys.permission(UserPermission.exportAllAttendance),
  );

  AuthAuthenticated signedInWith(Set<UserPermission> permissions) =>
      AuthAuthenticated(
        authUser: const AuthUser(
          uid: 'caller-auth-id',
          email: 'caller@example.com',
          emailVerified: true,
          idToken: 'token',
        ),
        userData: User(
          uid: 'caller-id',
          name: 'أمين الخدمة',
          permissions: PermissionsSet.fromSet(permissions),
        ),
      );
  final withoutExport = signedInWith({UserPermission.approved});
  final withExport = signedInWith({
    UserPermission.approved,
    UserPermission.exportAllAttendance,
  });

  late StreamController<AuthState> authStates;

  setUp(() => authStates = StreamController.broadcast());
  tearDown(() => authStates.close());
  tearDown(defaultTearDown);

  Future<void> openEditorSignedInAs(
    WidgetTester tester,
    AuthState initialAuthState,
  ) async {
    final authBloc = MockAuthBloc();
    whenListen(authBloc, authStates.stream, initialState: initialAuthState);
    final database = MockDatabaseService();
    when(() => database.users).thenReturn(_MockUsersDAO());
    when(() => database.userPermissions).thenReturn(_MockUserPermissionsDAO());
    when(() => database.invitations).thenReturn(_MockInvitationsDAO());
    final logging = FakeLoggingService();
    initGlobalProviderContainer([
      authBlocProvider.overrideWithValue(authBloc),
      databaseServiceProvider.overrideWithValue(database),
      loggingServiceProvider.overrideWithValue(logging),
      analyticsServiceProvider.overrideWithValue(
        AnalyticsService([RecordingAnalyticsProvider()], logging),
      ),
      featureFlagsRepoProvider.overrideWithValue(FakeFeatureFlagsRepo()),
    ]);

    await tester.pumpWidget(
      MaterialUiTestApp.withThemeAndLocale(
        child: const EditUserScreen(
          intent: UpdateUser(
            user: User(
              uid: 'edited-id',
              name: 'الخادم المعدَّل',
              authId: 'edited-auth-id',
              email: 'edited@example.com',
            ),
          ),
        ),
      ),
    );
  }

  Future<void> receiveAuthState(WidgetTester tester, AuthState state) async {
    authStates.add(state);
    await tester.pump();
    await tester.pump();
  }

  testWidgets('a permission the caller is given or loses while the editor is '
      'open appears and disappears', (tester) async {
    await openEditorSignedInAs(tester, withoutExport);
    expect(exportAttendance, findsNothing);

    await receiveAuthState(tester, withExport);
    expect(exportAttendance, findsOneWidget);

    await receiveAuthState(tester, withoutExport);
    expect(exportAttendance, findsNothing);
  });

  testWidgets('renewing the sign-in keeps the permissions that are offered', (
    tester,
  ) async {
    await openEditorSignedInAs(tester, withExport);

    await receiveAuthState(tester, AuthLoading(previousState: withExport));

    expect(exportAttendance, findsOneWidget);
  });
}
