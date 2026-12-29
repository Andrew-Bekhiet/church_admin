import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/invitations_dao.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/user_permissions_dao.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/users_dao.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/gender.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:church_admin/src/features/meetings/domain/models/study_year.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:church_admin/src/features/user_management/application/edit_user_cubit.dart';
import 'package:church_admin/src/features/user_management/application/user_form_state.dart';
import 'package:church_admin/src/features/user_management/data/models/admin_on_data.dart';
import 'package:church_admin/src/features/user_management/data/models/permissions_set.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission.dart';
import 'package:church_admin/src/features/user_management/domain/mixed_service_scopes_exception.dart';
import 'package:church_admin/src/features/user_management/domain/user_update.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../fakes/fake_logging_service.dart';
import '../../../fakes/mock_auth_bloc.dart';
import '../../../fakes/recording_analytics_provider.dart';

class _MockUserPermissionsDAO extends Mock implements UserPermissionsDAO {}

class _MockUsersDAO extends Mock implements UsersDAO {}

class _FakeInvitationsDAO extends Fake implements InvitationsDAO {}

void main() {
  late _MockUserPermissionsDAO permissionsDao;
  late _MockUsersDAO usersDao;
  late MockAuthBloc authBloc;

  EditUserCubit buildCubit(User user) => EditUserCubit(
    user: user,
    usersDao: usersDao,
    permissionsDao: permissionsDao,
    invitationsDao: _FakeInvitationsDAO(),
    authBloc: authBloc,
    analyticsService: AnalyticsService(
      [RecordingAnalyticsProvider()],
      FakeLoggingService(),
    ),
    loggingService: FakeLoggingService(),
  );

  setUpAll(() {
    registerFallbackValue(const PermissionsSet.empty());
    registerFallbackValue(const UserUpdate(uid: ''));
  });

  setUp(() {
    permissionsDao = _MockUserPermissionsDAO();
    usersDao = _MockUsersDAO();
    authBloc = MockAuthBloc();

    when(() => authBloc.currentUserData).thenReturn(
      const User(
        uid: 'manager',
        name: 'مدير',
        permissions: PermissionsSet.fromSet({UserPermission.manageAllUsers}),
      ),
    );
    when(
      () => permissionsDao.updateUserPermissions(
        userId: any(named: 'userId'),
        newPermissions: any(named: 'newPermissions'),
        oldPermissions: any(named: 'oldPermissions'),
        newAdminOn: any(named: 'newAdminOn'),
        oldAdminOn: any(named: 'oldAdminOn'),
      ),
    ).thenAnswer((_) async {});
    when(() => usersDao.updateUser(any())).thenAnswer((_) async {});
  });

  const service = Service(id: 's1', name: 'مدارس الأحد');
  const wholeService = AdminOnData(permissionId: 'whole', service: service);
  final third = StudyYear(order: 3, name: 'ثالثة ابتدائي');
  final thirdYear = AdminOnData(
    permissionId: 'third',
    service: service,
    serviceStudyYearData: third,
  );
  final person = Person(id: 'p1', name: 'مينا');

  void signInAsManagerOf(
    Service managedService, {
    StudyYear? studyYear,
    Gender gender = Gender.any,
  }) => when(() => authBloc.currentUserData).thenReturn(
    User(
      uid: 'manager',
      name: 'أمين',
      adminOn: [
        AdminOnData(
          permissionId: 'manager',
          service: managedService,
          serviceStudyYearData: studyYear,
          serviceGender: gender,
          serviceAdminOnUsers: true,
        ),
      ],
    ),
  );
  group('a servant who already has a service both as a whole and by study '
      'year', () {
    final servant = User(
      uid: 'u1',
      name: 'مينا',
      person: person,
      adminOn: [wholeService, thirdYear],
    );

    blocTest<EditUserCubit, UserFormState>(
      'cannot have anything else saved, and nothing is written, until it is '
      'corrected',
      build: () => buildCubit(servant),
      act: (cubit) {
        cubit.setName('مينا سمير');

        return cubit.save();
      },
      verify: (cubit) {
        expect(
          cubit.state,
          isA<UserFormEditing>().having(
            (state) => state.error,
            'error',
            isA<MixedServiceScopesException>().having(
              (error) => error.services,
              'services',
              [service],
            ),
          ),
        );
        verifyNever(() => usersDao.updateUser(any()));
        verifyNever(
          () => permissionsDao.updateUserPermissions(
            userId: any(named: 'userId'),
            newPermissions: any(named: 'newPermissions'),
            oldPermissions: any(named: 'oldPermissions'),
            newAdminOn: any(named: 'newAdminOn'),
            oldAdminOn: any(named: 'oldAdminOn'),
          ),
        );
      },
    );

    blocTest<EditUserCubit, UserFormState>(
      'is saved once one of the two is removed',
      build: () => buildCubit(servant),
      act: (cubit) async {
        await cubit.save();
        cubit.setAdminOn([thirdYear]);
        await cubit.save();
      },
      verify: (cubit) {
        expect(cubit.state, isA<UserFormSaved>());
        expect(
          verify(
            () => permissionsDao.updateUserPermissions(
              userId: servant.uid,
              newPermissions: any(named: 'newPermissions'),
              oldPermissions: any(named: 'oldPermissions'),
              newAdminOn: captureAny(named: 'newAdminOn'),
              oldAdminOn: any(named: 'oldAdminOn'),
            ),
          ).captured,
          [
            [thirdYear],
          ],
        );
      },
    );

    blocTest<EditUserCubit, UserFormState>(
      'must be corrected by someone who manages the servants of that service',
      setUp: () => signInAsManagerOf(service),
      build: () => buildCubit(servant),
      act: (cubit) => cubit.save(),
      verify: (cubit) => expect(
        cubit.state,
        isA<UserFormEditing>().having(
          (state) => state.error,
          'error',
          isA<MixedServiceScopesException>(),
        ),
      ),
    );

    blocTest<EditUserCubit, UserFormState>(
      'must be corrected by a manager of its girls when both scopes are for '
      'girls',
      setUp: () => signInAsManagerOf(service, gender: Gender.female),
      build: () => buildCubit(
        servant.copyWith(
          adminOn: [
            wholeService.copyWith(serviceGender: Gender.female),
            thirdYear.copyWith(serviceGender: Gender.female),
          ],
        ),
      ),
      act: (cubit) => cubit.save(),
      verify: (cubit) => expect(
        cubit.state,
        isA<UserFormEditing>().having(
          (state) => state.error,
          'error',
          isA<MixedServiceScopesException>(),
        ),
      ),
    );

    for (final (described, signIn) in [
      (
        'someone who manages another service',
        () => signInAsManagerOf(const Service(id: 's2', name: 'خدمة الشباب')),
      ),
      (
        'a manager of one of its study years, who could not give the whole '
            'service back',
        () => signInAsManagerOf(service, studyYear: third),
      ),
      (
        'a manager of its girls, who could not give the whole service back',
        () => signInAsManagerOf(service, gender: Gender.female),
      ),
    ]) {
      blocTest<EditUserCubit, UserFormState>(
        'can have other changes saved by $described',
        setUp: signIn,
        build: () => buildCubit(servant),
        act: (cubit) {
          cubit.setName('مينا سمير');

          return cubit.save();
        },
        verify: (cubit) {
          expect(cubit.state, isA<UserFormSaved>());
          final update =
              verify(() => usersDao.updateUser(captureAny())).captured.single
                  as UserUpdate;
          expect(update.name, 'مينا سمير');
        },
      );
    }
  });

  blocTest<EditUserCubit, UserFormState>(
    'a manager of one study year cannot add it to a servant of the whole '
    'service',
    setUp: () => signInAsManagerOf(service, studyYear: third),
    build: () => buildCubit(
      User(
        uid: 'u1',
        name: 'مينا',
        person: person,
        adminOn: const [wholeService],
      ),
    ),
    act: (cubit) {
      cubit.setAdminOn([wholeService, thirdYear]);

      return cubit.save();
    },
    verify: (cubit) => expect(
      cubit.state,
      isA<UserFormEditing>().having(
        (state) => state.error,
        'error',
        isA<MixedServiceScopesException>().having(
          (error) => error.services,
          'services',
          [service],
        ),
      ),
    ),
  );

  blocTest<EditUserCubit, UserFormState>(
    'a mix drafted in a service the manager has no say in is left out of the '
    'save rather than refused',
    setUp: () =>
        signInAsManagerOf(const Service(id: 's2', name: 'خدمة الشباب')),
    build: () => buildCubit(
      User(uid: 'u1', name: 'مينا', person: person, adminOn: [thirdYear]),
    ),
    act: (cubit) {
      cubit.setAdminOn([wholeService, thirdYear]);

      return cubit.save();
    },
    verify: (cubit) {
      expect(cubit.state, isA<UserFormSaved>());
      expect(
        verify(
          () => permissionsDao.updateUserPermissions(
            userId: any(named: 'userId'),
            newPermissions: any(named: 'newPermissions'),
            oldPermissions: any(named: 'oldPermissions'),
            newAdminOn: captureAny(named: 'newAdminOn'),
            oldAdminOn: any(named: 'oldAdminOn'),
          ),
        ).captured,
        [
          [thirdYear],
        ],
      );
    },
  );
}
