import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/analytics/domain/models/attempt_outcome.dart';
import 'package:church_admin/src/core/services/functions_service.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/gender.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:church_admin/src/features/meetings/domain/models/study_year.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:church_admin/src/features/user_management/application/create_user_cubit.dart';
import 'package:church_admin/src/features/user_management/application/user_form_cubit.dart';
import 'package:church_admin/src/features/user_management/application/user_form_state.dart';
import 'package:church_admin/src/features/user_management/data/models/admin_on_data.dart';
import 'package:church_admin/src/features/user_management/data/models/permissions_set.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission.dart';
import 'package:church_admin/src/features/user_management/domain/create_user_request.dart';
import 'package:church_admin/src/features/user_management/domain/invitation_choice.dart';
import 'package:church_admin/src/features/user_management/domain/mixed_service_scopes_exception.dart';
import 'package:church_admin/src/features/user_management/domain/person_link.dart';
import 'package:church_admin/src/features/user_management/domain/user_draft.dart';
import 'package:church_admin/src/features/user_management/domain/user_form_validation_error.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../fakes/fake_logging_service.dart';
import '../../../fakes/recording_analytics_provider.dart';

class _MockFunctionsService extends Mock implements FunctionsService {}

void main() {
  group('CreateUserCubit', () {
    late _MockFunctionsService functions;
    late RecordingAnalyticsProvider analytics;

    final validDraft = UserDraft(
      name: 'مينا',
      email: '',
      person: LinkExistingPerson(
        Person(id: 'p1', name: 'مينا'),
      ),
      permissions: const PermissionsSet.empty(),
      adminOn: const [],
      invitation: const NoInvitation(),
    );

    const draftPermissions = PermissionsSet.fromSet({
      UserPermission.approved,
      UserPermission.exportAllData,
    });

    CreateUserCubit buildCubit({UserDraft? initial}) => CreateUserCubit(
      initial: initial ?? validDraft,
      functions: functions,
      analyticsService: AnalyticsService([analytics], FakeLoggingService()),
      loggingService: FakeLoggingService(),
    );

    setUpAll(() {
      registerFallbackValue(
        CreateUserRequest.fromDraft(const UserDraft.empty()),
      );
    });

    setUp(() {
      functions = _MockFunctionsService();
      analytics = RecordingAnalyticsProvider();
    });

    blocTest<CreateUserCubit, UserFormState>(
      'a name already taken on the server is tracked as the failure kind',
      setUp: () => when(() => functions.createUser(any())).thenThrow(
        FirebaseFunctionsException(
          code: 'already-exists',
          message: 'user/name-taken',
        ),
      ),
      build: buildCubit,
      act: (cubit) => cubit.save(),
      verify: (_) => expect(
        analytics.trackedEventsOf<UserCreate>().single,
        isA<UserCreate>()
            .having(
              (event) => event.outcome,
              'outcome',
              isA<AttemptFailed>().having(
                (outcome) => outcome.kind,
                'kind',
                'name_taken',
              ),
            )
            .having(
              (event) => event.personLink,
              'personLink',
              validDraft.person,
            ),
      ),
    );

    blocTest<CreateUserCubit, UserFormState>(
      'a permission dropped for its missing prerequisite is not counted as granted',
      setUp: () => when(
        () => functions.createUser(any()),
      ).thenAnswer((_) async => 'new-uid'),
      build: () => buildCubit(
        initial: validDraft.copyWith(permissions: draftPermissions),
      ),
      act: (cubit) => cubit.save(),
      verify: (_) => expect(
        analytics.trackedEventsOf<UserCreate>().single.permissionCount,
        1,
      ),
    );

    blocTest<CreateUserCubit, UserFormState>(
      'saving an incomplete form reports a validation error and stays editable',
      build: () => buildCubit(initial: const UserDraft.empty()),
      act: (cubit) => cubit.save(),
      expect: () => [
        isA<UserFormEditing>().having(
          (s) => s.error,
          'error',
          isA<UserFormValidationError>(),
        ),
      ],
    );

    group('a new servant on a service', () {
      const sundaySchool = Service(id: 's1', name: 'مدارس الأحد');
      const youth = Service(id: 's2', name: 'خدمة الشباب');
      final third = StudyYear(order: 3, name: 'ثالثة ابتدائي');
      final fourth = StudyYear(order: 4, name: 'رابعة ابتدائي');

      UserFormCubit cubitWith(List<AdminOnData> adminOn) =>
          buildCubit(initial: validDraft.copyWith(adminOn: adminOn));

      setUp(
        () => when(
          () => functions.createUser(any()),
        ).thenAnswer((_) async => 'new-uid'),
      );

      blocTest<UserFormCubit, UserFormState>(
        'and one of its study years is refused, naming that service only',
        build: () => cubitWith([
          AdminOnData(
            permissionId: '',
            service: sundaySchool,
            serviceStudyYearData: third,
            serviceGender: Gender.male,
          ),
          const AdminOnData(
            permissionId: '',
            service: sundaySchool,
            serviceGender: Gender.female,
          ),
          const AdminOnData(permissionId: '', service: youth),
        ]),
        act: (cubit) => cubit.save(),
        expect: () => [
          isA<UserFormEditing>().having(
            (state) => state.error,
            'error',
            isA<MixedServiceScopesException>().having(
              (error) => error.services,
              'services',
              [sundaySchool],
            ),
          ),
        ],
      );

      blocTest<UserFormCubit, UserFormState>(
        'may serve several of its study years and the whole of another',
        build: () => cubitWith([
          for (final studyYear in [third, fourth])
            AdminOnData(
              permissionId: '',
              service: sundaySchool,
              serviceStudyYearData: studyYear,
            ),
          const AdminOnData(permissionId: '', service: youth),
        ]),
        act: (cubit) => cubit.save(),
        expect: () => [isA<UserFormSaving>(), isA<UserFormSaved>()],
      );
    });

    blocTest<CreateUserCubit, UserFormState>(
      'saving a complete form creates the user and reports the new uid',
      setUp: () => when(
        () => functions.createUser(any()),
      ).thenAnswer((_) async => 'new-uid'),
      build: buildCubit,
      act: (cubit) => cubit.save(),
      expect: () => [
        isA<UserFormSaving>(),
        isA<UserFormSaved>().having((s) => s.uid, 'uid', 'new-uid'),
      ],
    );

    blocTest<CreateUserCubit, UserFormState>(
      'a failed creation surfaces the error and returns to editing',
      setUp: () => when(
        () => functions.createUser(any()),
      ).thenThrow(Exception('boom')),
      build: buildCubit,
      act: (cubit) => cubit.save(),
      expect: () => [
        isA<UserFormSaving>(),
        isA<UserFormEditing>().having(
          (s) => s.error,
          'error',
          isA<Exception>(),
        ),
      ],
    );

    blocTest<CreateUserCubit, UserFormState>(
      'the email is stored trimmed and lowercased',
      build: buildCubit,
      act: (cubit) => cubit.setEmail('  Mina@Example.COM  '),
      expect: () => [
        isA<UserFormEditing>().having(
          (s) => s.draft.email,
          'email',
          'mina@example.com',
        ),
      ],
    );

    blocTest<CreateUserCubit, UserFormState>(
      'selecting an existing person gives the user that person name',
      build: () => buildCubit(initial: const UserDraft.empty()),
      act: (cubit) => cubit.selectPerson(
        LinkExistingPerson(Person(id: 'p2', name: 'كيرلس')),
      ),
      expect: () => [
        isA<UserFormEditing>().having((s) => s.draft.name, 'name', 'كيرلس'),
      ],
    );

    blocTest<CreateUserCubit, UserFormState>(
      'when creating a new person the user name names the person too',
      build: () => buildCubit(
        initial: const UserDraft.empty().copyWith(
          person: const CreateNewPerson(name: '', gender: Gender.male),
        ),
      ),
      act: (cubit) => cubit.setName('يوسف'),
      expect: () => [
        isA<UserFormEditing>()
            .having((s) => s.draft.name, 'name', 'يوسف')
            .having(
              (s) => s.draft.person,
              'person',
              const CreateNewPerson(name: 'يوسف', gender: Gender.male),
            ),
      ],
    );
  });
}
