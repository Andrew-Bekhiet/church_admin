import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/home/application/home_cubit.dart';
import 'package:church_admin/src/features/home/application/home_state.dart';
import 'package:church_admin/src/features/user_management/data/models/permissions_set.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../utils.dart';
import '../support/home_cubit_fixture.dart';

void main() {
  late HomeCubitFixture fixture;

  setUp(() => fixture = HomeCubitFixture());

  tearDown(defaultTearDown);

  group('signed-in user', () {
    const manager = User(
      uid: 'manager',
      name: 'manager',
      permissions: PermissionsSet.fromSet({UserPermission.manageAllUsers}),
    );

    blocTest<HomeCubit, HomeState>(
      'the account is the signed-in user',
      setUp: () => fixture = HomeCubitFixture(
        userDataStream: Stream.value(manager),
      ),
      build: () => fixture.buildCubit(),
      wait: Duration.zero,
      verify: (cubit) => expect(cubit.state.account, manager),
    );

    blocTest<HomeCubit, HomeState>(
      'signing out clears the account',
      setUp: () => fixture = HomeCubitFixture(
        userDataStream: Stream.fromIterable([manager, null]),
      ),
      build: () => fixture.buildCubit(),
      wait: Duration.zero,
      verify: (cubit) => expect(cubit.state.account, isNull),
    );

    blocTest<HomeCubit, HomeState>(
      'signing out ends the signed-in session',
      build: () => fixture.buildCubit(),
      act: (cubit) => cubit.signOut(),
      verify: (_) => expect(fixture.authRepository.isSignedIn, isFalse),
    );

    int? lostNotebookMarks;
    blocTest<HomeCubit, HomeState>(
      'signing out tells how many queued notebook marks were lost',
      setUp: () {
        fixture.lostNotebookMarks = 2;
      },
      build: () => fixture.buildCubit(),
      act: (cubit) async {
        lostNotebookMarks = await cubit.signOut();
      },
      verify: (_) => expect(lostNotebookMarks, fixture.lostNotebookMarks),
    );

    blocTest<HomeCubit, HomeState>(
      'signing out requires local authentication before the next use',
      build: () => fixture.buildCubit(),
      act: (cubit) => cubit.signOut(),
      verify: (_) =>
          expect(fixture.localAuthService.shouldAuthenticate, isTrue),
    );
  });
}
