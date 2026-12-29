import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/logging/domain/models/log_record.dart';
import 'package:church_admin/src/core/services/functions_service.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:church_admin/src/features/user_management/application/create_user_cubit.dart';
import 'package:church_admin/src/features/user_management/application/user_form_state.dart';
import 'package:church_admin/src/features/user_management/data/models/permissions_set.dart';
import 'package:church_admin/src/features/user_management/domain/create_user_request.dart';
import 'package:church_admin/src/features/user_management/domain/invitation_choice.dart';
import 'package:church_admin/src/features/user_management/domain/person_link.dart';
import 'package:church_admin/src/features/user_management/domain/user_draft.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../fakes/fake_logging_service.dart';

class _MockFunctionsService extends Mock implements FunctionsService {}

void main() {
  setUpAll(() {
    registerFallbackValue(CreateUserRequest.fromDraft(const UserDraft.empty()));
  });

  group('a save in flight', () {
    late _MockFunctionsService functions;
    late Completer<String> response;

    setUp(() {
      functions = _MockFunctionsService();
      response = Completer<String>();
      when(
        () => functions.createUser(any()),
      ).thenAnswer((_) => response.future);
    });

    blocTest<CreateUserCubit, UserFormState>(
      'save_whenDraftChangesDuringRequest_staysSavingUntilCompletion',
      build: () => CreateUserCubit(
        initial: UserDraft(
          name: 'مينا',
          email: '',
          person: LinkExistingPerson(Person(id: 'p1', name: 'مينا')),
          permissions: const PermissionsSet.empty(),
          adminOn: const [],
          invitation: const NoInvitation(),
        ),
        functions: functions,
        analyticsService: AnalyticsService.I,
        loggingService: LoggingService.I,
      ),
      act: (cubit) async {
        final firstSave = cubit.save();
        expect(cubit.state, isA<UserFormSaving>());

        cubit.setEmail('later@example.com');
        expect(cubit.state, isA<UserFormSaving>());

        final secondSave = cubit.save();
        expect(cubit.state, isA<UserFormSaving>());

        response.complete('new-uid');
        await Future.wait([firstSave, secondSave]);
      },
      verify: (cubit) => expect(
        cubit.state,
        isA<UserFormSaved>().having((state) => state.uid, 'uid', 'new-uid'),
      ),
    );
  });

  group('error reports', () {
    late _MockFunctionsService functions;
    late FakeLoggingService logging;
    final rejected = StateError('createUser rejected');

    CreateUserCubit cubitWithValidDraft() => CreateUserCubit(
      initial: UserDraft(
        name: 'مينا',
        email: '',
        person: LinkExistingPerson(Person(id: 'p1', name: 'مينا')),
        permissions: const PermissionsSet.empty(),
        adminOn: const [],
        invitation: const NoInvitation(),
      ),
      functions: functions,
      loggingService: logging,
      analyticsService: AnalyticsService.I,
    );

    setUp(() {
      functions = _MockFunctionsService();
      logging = FakeLoggingService();
    });

    blocTest<CreateUserCubit, UserFormState>(
      'a failed save reports its error with the stack',
      setUp: () => when(() => functions.createUser(any())).thenThrow(rejected),
      build: cubitWithValidDraft,
      act: (cubit) => cubit.save(),
      verify: (_) => expect(
        logging.reportedExceptions.single,
        isA<LogRecord>()
            .having((r) => r.error, 'error', rejected)
            .having((r) => r.stackTrace, 'stackTrace', isNotNull),
      ),
    );

    blocTest<CreateUserCubit, UserFormState>(
      'a save that succeeds after the form closed reports nothing',
      build: cubitWithValidDraft,
      act: (cubit) async {
        final response = Completer<String>();
        when(
          () => functions.createUser(any()),
        ).thenAnswer((_) => response.future);

        final save = cubit.save();
        await cubit.close();
        response.complete('new-uid');
        await save;
      },
      verify: (_) => expect(logging.reportedExceptions, isEmpty),
    );
  });
}
