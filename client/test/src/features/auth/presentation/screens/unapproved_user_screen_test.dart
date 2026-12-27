import 'dart:async';

import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_bloc.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_event.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_state.dart';
import 'package:church_admin/src/features/auth/domain/models/auth_user.dart';
import 'package:church_admin/src/features/user_management/data/models/permissions_set.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import '../../../../core/services/router/support/route_guard_inputs_fixture.dart';
import '../../../../utils.dart';
import 'unapproved_user_screen_test.mocks.dart';

late ProviderContainer container;

@GenerateNiceMocks([
  MockSpec<AuthBloc>(),
])
void main() {
  setUp(_setUp);
  tearDown(defaultTearDown);

  group(
    'Unapproved User Screen =>',
    () {
      group(
        'Route',
        () {
          test(
            'Redirects to login if user is not authenticated',
            () async {
              when(container.read(authBlocProvider).state)
                  .thenReturn(const AuthUnauthenticated());

              expect(
                const UnapprovedUserRoute().redirect(
                  RouteGuardInputsFixture.lookingAt(
                    container.read(authBlocProvider),
                  ),
                ),
                const LoginRoute(),
              );
            },
          );
          test(
            'Redirects to home if user is approved',
            () async {
              when(container.read(authBlocProvider).state).thenReturn(
                const AuthAuthenticated(
                  authUser: AuthUser(
                    uid: '123',
                    email: 'test@test.com',
                    emailVerified: true,
                    idToken: 'token',
                    claims: {AuthUser.hasuraUserIdKey: '123'},
                  ),
                  userData: User(
                    uid: '123',
                    name: 'test',
                    permissions: PermissionsSet.fromSet({
                      UserPermission.approved,
                    }),
                  ),
                ),
              );

              expect(
                const UnapprovedUserRoute().redirect(
                  RouteGuardInputsFixture.lookingAt(
                    container.read(authBlocProvider),
                  ),
                ),
                const HomeScreenRoute(),
              );
            },
          );

          test('Stays on screen if user is not approved', () async {
            when(container.read(authBlocProvider).state).thenReturn(
              const AuthAuthenticated(
                authUser: AuthUser(
                  uid: '123',
                  email: 'test@test.com',
                  emailVerified: true,
                  idToken: 'token',
                ),
                userData: User(
                  uid: '123',
                  name: 'test',
                ),
              ),
            );

            expect(
              const UnapprovedUserRoute().redirect(
                RouteGuardInputsFixture.lookingAt(
                  container.read(authBlocProvider),
                ),
              ),
              isNull,
            );
          });
        },
      );
    },
  );
}

void _setUp() {
  provideDummy<AuthState>(const AuthUnauthenticated());

  final overrides = [
    _setUpAuthBloc(),
  ];

  container = initGlobalProviderContainer(overrides);
}

Override _setUpAuthBloc() {
  final authBloc = MockAuthBloc();
  late final streamController = StreamController<AuthState>.broadcast();

  const state = AuthAuthenticated(
    authUser: AuthUser(
      uid: '123',
      email: 'test@test.com',
      emailVerified: true,
      idToken: 'token',
    ),
  );

  when(authBloc.state).thenReturn(state);

  when(authBloc.stream).thenAnswer((_) async* {
    yield state;
    yield* streamController.stream;
  });
  when(authBloc.add(any)).thenAnswer((i) {
    final event = i.positionalArguments.single as AuthEvent;
    if (event is ReloadUser) {
      streamController.add(
        const AuthAuthenticated(
          authUser: AuthUser(
            uid: '123',
            email: 'test@test.com',
            emailVerified: true,
            idToken: 'token',
            claims: {'approved': true},
          ),
        ),
      );
    }
  });

  return authBlocProvider.overrideWith((ref) {
    ref.onDispose(streamController.close);

    return authBloc;
  });
}
