import 'package:church_admin/church_admin.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../fakes/fake_logging_service.dart';
import '../../../../fakes/fake_persons_dao.dart';
import '../../../../fakes/mock_auth_bloc.dart';
import '../../../../fakes/mock_database_service.dart';

void main() {
  const servantUid = 'servant';
  late FakePersonsDAO persons;
  late FakeLoggingService logging;

  setUp(() {
    persons = FakePersonsDAO();
    logging = FakeLoggingService();
    final authBloc = MockAuthBloc();
    when(() => authBloc.currentUser).thenReturn(
      const AuthUser(
        uid: servantUid,
        email: 'servant@example.com',
        emailVerified: true,
        idToken: 'token',
      ),
    );
    final database = MockDatabaseService();
    when(() => database.persons).thenReturn(persons);
    initGlobalProviderContainer([
      authBlocProvider.overrideWithValue(authBloc),
      databaseServiceProvider.overrideWithValue(database),
      loggingServiceProvider.overrideWithValue(logging),
    ]);
  });

  Future<void> save(WidgetTester tester) async {
    await tester.tap(find.byKey(UpdateUserSpiritDataScreenKeys.saveButton));
    await tester.pumpAndSettle();
  }

  testWidgets('a failed save reports the names of the fields changed since the '
      'last save, without their values', (tester) async {
    final today = clock.now();
    final person = Person(
      id: 'person-1',
      name: 'مينا',
      lastConfession: LastRecordedByInfo(time: today, recordedBy: servantUid),
      lastKodas: LastRecordedByInfo(time: today, recordedBy: 'someone else'),
    );
    await tester.pumpWidget(
      MaterialApp(
        scaffoldMessengerKey: scaffoldMessengerKey,
        home: UpdateUserSpiritDataScreen(userData: person),
      ),
    );

    persons.saveError = Exception('offline');
    await save(tester);
    Navigator.of(tester.element(find.byType(CAErrorDialog))).pop();
    await tester.pumpAndSettle();
    persons.saveError = null;
    await save(tester);
    persons.saveError = Exception('offline');
    await save(tester);

    expect(logging.reportedErrors.map((report) => report.data), [
      {
        'objectType': 'Person',
        'objectId': 'person-1',
        'changedFields': ['lastKodas'],
      },
      {
        'objectType': 'Person',
        'objectId': 'person-1',
        'changedFields': isEmpty,
      },
    ]);
  });
}
