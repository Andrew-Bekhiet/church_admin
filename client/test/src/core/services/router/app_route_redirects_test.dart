import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/services/router/app_route_redirects.dart';
import 'package:church_admin/src/core/services/router/redirect_loop_exception.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_state.dart';
import 'package:church_admin/src/features/auth/domain/models/auth_user.dart';
import 'package:church_admin/src/features/user_management/data/models/permissions_set.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../fakes/fake_logging_service.dart';
import '../../../fakes/mock_auth_bloc.dart';
import 'support/route_guard_inputs_fixture.dart';

void main() {
  const userWithoutPersonRecord = AuthAuthenticated(
    authUser: AuthUser(
      uid: 'uid',
      email: 'user@example.com',
      emailVerified: true,
      idToken: 'token',
      claims: {AuthUser.hasuraUserIdKey: 'hasura-user-id'},
    ),
    userData: User(
      uid: 'uid',
      name: 'name',
      permissions: PermissionsSet.fromSet({UserPermission.approved}),
    ),
  );

  late FakeLoggingService logging;
  late MockAuthBloc authBloc;
  late AppRouteRedirects redirects;

  setUp(() {
    logging = FakeLoggingService();
    authBloc = MockAuthBloc();
    when(() => authBloc.state).thenReturn(const AuthUnauthenticated());
    redirects = AppRouteRedirects(
      inputs: RouteGuardInputsFixture.lookingAt(authBloc),
      loggingService: logging,
    );
  });

  test(
    'redirects that never settle are reported with the stack they end on',
    () {
      when(() => authBloc.state).thenReturn(userWithoutPersonRecord);

      final resolved = redirects.resolve([AppRoute.home]);

      expect(
        logging.reportedErrors.single.error,
        isA<RedirectLoopException>().having(
          (exception) => exception.stack,
          'stack',
          resolved,
        ),
      );
    },
  );

  test('redirects that settle are not reported', () {
    final resolved = redirects.resolve([AppRoute.home]);

    expect(resolved, const [LoginRoute()]);
    expect(logging.reportedErrors, isEmpty);
  });
}
