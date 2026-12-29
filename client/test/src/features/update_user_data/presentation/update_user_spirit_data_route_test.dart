import 'dart:async';

import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/persons_dao.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/widgets/ca_error_dialog.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_state.dart';
import 'package:church_admin/src/features/auth/domain/models/auth_user.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:church_admin/src/features/history/data/models/last_recorded_by_info.dart';
import 'package:church_admin/src/features/update_user_data/presentation/screens/update_user_spirit_data_screen.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../fakes/fake_logging_service.dart';
import '../../../fakes/mock_auth_bloc.dart';
import '../../../fakes/mock_database_service.dart';
import '../../../material_ui_test_app.dart';
import '../../../utils.dart';

class _MockPersonsDAO extends Mock implements PersonsDAO {}

void main() {
  final today = DateTime(2026, 6, 15);
  final lastCommunion = today.subtract(const Duration(days: 3));
  final lastConfession = today.subtract(const Duration(days: 10));
  final person = Person(
    id: 'person-id',
    name: 'خادم',
    lastKodas: LastRecordedByInfo(time: lastCommunion),
    lastConfession: LastRecordedByInfo(time: lastConfession),
  );

  const authUser = AuthUser(
    uid: 'auth-id',
    email: 'me@example.com',
    emailVerified: true,
    idToken: 'token',
    claims: {AuthUser.hasuraUserIdKey: 'my-id'},
  );

  late StreamController<AuthState> authStates;
  late _MockPersonsDAO persons;

  setUp(() {
    authStates = StreamController.broadcast();
    addTearDown(authStates.close);
    final authBloc = MockAuthBloc();
    when(
      () => authBloc.state,
    ).thenReturn(const AuthAuthenticated(authUser: authUser));
    when(() => authBloc.stream).thenAnswer((_) => authStates.stream);
    persons = _MockPersonsDAO();
    final database = MockDatabaseService();
    when(() => database.persons).thenReturn(persons);
    initGlobalProviderContainer([
      authBlocProvider.overrideWithValue(authBloc),
      databaseServiceProvider.overrideWithValue(database),
      loggingServiceProvider.overrideWithValue(FakeLoggingService()),
    ]);
  });

  tearDown(defaultTearDown);

  Future<void> openRoute(WidgetTester tester) => tester.pumpWidget(
    MaterialUiTestApp.withThemeAndLocale(
      child: Builder(builder: const UpdateUserSpiritDataRoute().build),
    ),
  );

  Future<void> loadMyData(WidgetTester tester) async {
    authStates.add(
      AuthAuthenticated(
        authUser: authUser,
        userData: User(uid: 'my-id', name: person.name, person: person),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> save(WidgetTester tester) => withClock(
    Clock.fixed(today),
    () async {
      await tester.tap(find.byKey(UpdateUserSpiritDataScreenKeys.saveButton));
      await tester.pumpAndSettle();
    },
  );

  testWidgets("the form waits for the user's data and then opens", (
    tester,
  ) async {
    await openRoute(tester);
    expect(find.byKey(UpdateUserSpiritDataScreenKeys.saveButton), findsNothing);

    await loadMyData(tester);

    expect(
      find.byKey(UpdateUserSpiritDataScreenKeys.saveButton),
      findsOneWidget,
    );
  });

  testWidgets('saving records each shown date as what it is', (tester) async {
    when(
      () => persons.updatePersonSpiritData(
        personId: person.id,
        lastConfession: lastConfession,
        lastKodas: lastCommunion,
      ),
    ).thenAnswer((_) async => person);
    await openRoute(tester);
    await loadMyData(tester);

    await save(tester);

    verify(
      () => persons.updatePersonSpiritData(
        personId: person.id,
        lastConfession: lastConfession,
        lastKodas: lastCommunion,
      ),
    );
    expect(find.byType(CAErrorDialog), findsNothing);
  });

  testWidgets('a save the server refuses is shown to the user', (tester) async {
    when(
      () => persons.updatePersonSpiritData(
        personId: person.id,
        lastConfession: lastConfession,
        lastKodas: lastCommunion,
      ),
    ).thenThrow(Exception('refused'));
    await openRoute(tester);
    await loadMyData(tester);

    await save(tester);

    expect(find.byType(CAErrorDialog), findsOneWidget);
  });
}
