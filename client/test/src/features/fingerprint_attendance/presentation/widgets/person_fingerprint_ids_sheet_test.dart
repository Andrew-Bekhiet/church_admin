import 'dart:async';

import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/fingerprint_ids_dao.dart';
import 'package:church_admin/src/core/widgets/confirmation_dialog.dart';
import 'package:church_admin/src/features/fingerprint_attendance/application/person_fingerprint_ids_cubit.dart';
import 'package:church_admin/src/features/fingerprint_attendance/domain/models/person_fingerprint_id.dart';
import 'package:church_admin/src/features/fingerprint_attendance/presentation/widgets/person_fingerprint_id_tile.dart';
import 'package:church_admin/src/features/fingerprint_attendance/presentation/widgets/person_fingerprint_ids_sheet.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../fakes/in_memory_fingerprint_ids_dao.dart';
import '../../../../material_ui_test_app.dart';

class _MockFingerprintIdsDAO extends Mock implements FingerprintIdsDAO {}

void main() {
  final person = Person(id: 'person-id', name: 'اسم المخدوم');
  final oldFingerprintId = PersonFingerprintId(
    id: 'old-code-id',
    employeeCode: '1042',
    addedAt: DateTime(2025, 3, 14, 12),
    addedBy: const User(uid: 'old-code-adder-id', name: 'مضيف الرقم القديم'),
  );
  final newFingerprintId = PersonFingerprintId(
    id: 'new-code-id',
    employeeCode: '2077',
    addedAt: DateTime(2026, 1, 9, 12),
    addedBy: const User(uid: 'new-code-adder-id', name: 'مضيف الرقم الجديد'),
  );

  late _MockFingerprintIdsDAO dao;

  setUp(() {
    dao = _MockFingerprintIdsDAO();
    when(() => dao.remove(any())).thenAnswer((_) async {});
  });

  Future<void> pumpSheetOver(
    WidgetTester tester,
    FingerprintIdsDAO fingerprintIdsDao,
  ) async {
    final cubit = PersonFingerprintIdsCubit(
      personId: person.id,
      fingerprintIdsDao: fingerprintIdsDao,
      loggingService: LoggingService.I,
    );
    addTearDown(cubit.close);

    await tester.pumpWidget(
      MaterialUiTestApp.withThemeAndLocale(
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: BlocProvider.value(
            value: cubit,
            child: PersonFingerprintIdsSheet(personName: person.name),
          ),
        ),
      ),
    );
  }

  Future<void> pumpSheetWhileLoading(
    WidgetTester tester,
    Stream<List<PersonFingerprintId>> fingerprintIds,
  ) {
    when(() => dao.streamOfPerson(person.id)).thenAnswer((_) => fingerprintIds);

    return pumpSheetOver(tester, dao);
  }

  Future<void> pumpSheetShowing(
    WidgetTester tester,
    Stream<List<PersonFingerprintId>> fingerprintIds,
  ) async {
    await pumpSheetWhileLoading(tester, fingerprintIds);
    await tester.pumpAndSettle();
  }

  testWidgets('every fingerprint number of the person is listed', (
    tester,
  ) async {
    await pumpSheetShowing(
      tester,
      Stream.value([oldFingerprintId, newFingerprintId]),
    );

    expect(
      [
        for (final fingerprintId in [oldFingerprintId, newFingerprintId])
          tester
              .widget<Text>(
                find.byKey(
                  PersonFingerprintIdTileKeys.employeeCodeFor(fingerprintId.id),
                ),
              )
              .data,
      ],
      [oldFingerprintId.employeeCode, newFingerprintId.employeeCode],
    );
  });

  testWidgets('a fingerprint number names the user who added it', (
    tester,
  ) async {
    await pumpSheetShowing(
      tester,
      Stream.value([oldFingerprintId, newFingerprintId]),
    );

    final addedByAndDate = tester.widget<Text>(
      find.byKey(
        PersonFingerprintIdTileKeys.addedByAndDateFor(newFingerprintId.id),
      ),
    );
    expect(addedByAndDate.data, contains(newFingerprintId.addedBy.name));
  });

  testWidgets('a fingerprint number shows the day it was added', (
    tester,
  ) async {
    await pumpSheetShowing(tester, Stream.value([newFingerprintId]));

    final addedByAndDate = tester.widget<Text>(
      find.byKey(
        PersonFingerprintIdTileKeys.addedByAndDateFor(newFingerprintId.id),
      ),
    );
    expect(
      addedByAndDate.data,
      contains(DateFormat.yMd('ar-EG').format(newFingerprintId.addedAt)),
    );
  });

  testWidgets('a person without fingerprint numbers sees what they are for', (
    tester,
  ) async {
    await pumpSheetShowing(tester, Stream.value([]));

    expect(
      find.byKey(PersonFingerprintIdsSheetKeys.emptyNotice),
      findsOneWidget,
    );
  });

  testWidgets('a progress indicator shows until the numbers arrive', (
    tester,
  ) async {
    final neverLoaded = StreamController<List<PersonFingerprintId>>();
    addTearDown(neverLoaded.close);

    await pumpSheetWhileLoading(tester, neverLoaded.stream);

    expect(
      find.byKey(PersonFingerprintIdsSheetKeys.loadingIndicator),
      findsOneWidget,
    );
  });

  testWidgets('numbers that fail to load are reported instead of an add form', (
    tester,
  ) async {
    await pumpSheetShowing(tester, Stream.error(Exception('offline')));

    expect(
      find.byKey(PersonFingerprintIdsSheetKeys.loadErrorNotice),
      findsOneWidget,
    );
    expect(
      find.byKey(PersonFingerprintIdsSheetKeys.employeeCodeField),
      findsNothing,
    );
  });

  testWidgets('removing a number asks for confirmation first', (tester) async {
    await pumpSheetShowing(
      tester,
      Stream.value([oldFingerprintId, newFingerprintId]),
    );

    await tester.tap(
      find.byKey(
        PersonFingerprintIdTileKeys.removeButtonFor(oldFingerprintId.id),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(ConfirmationDialogKeys.confirmButton), findsOneWidget);
    verifyNever(() => dao.remove(any()));
  });

  testWidgets('confirming the removal removes only that number', (
    tester,
  ) async {
    final server = InMemoryFingerprintIdsDAO(
      idsByPersonId: {
        person.id: [oldFingerprintId, newFingerprintId],
      },
    );
    await pumpSheetOver(tester, server);
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(
        PersonFingerprintIdTileKeys.removeButtonFor(oldFingerprintId.id),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(ConfirmationDialogKeys.confirmButton));
    await tester.pumpAndSettle();

    expect(server.employeeCodesOf(person.id), [
      newFingerprintId.employeeCode,
    ]);
  });

  testWidgets('cancelling the removal keeps the number', (tester) async {
    final server = InMemoryFingerprintIdsDAO(
      idsByPersonId: {
        person.id: [oldFingerprintId, newFingerprintId],
      },
    );
    await pumpSheetOver(tester, server);
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(
        PersonFingerprintIdTileKeys.removeButtonFor(oldFingerprintId.id),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(ConfirmationDialogKeys.cancelButton));
    await tester.pumpAndSettle();

    expect(server.employeeCodesOf(person.id), [
      oldFingerprintId.employeeCode,
      newFingerprintId.employeeCode,
    ]);
  });
}
