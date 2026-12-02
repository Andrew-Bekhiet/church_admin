import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../../fakes/fake_ash_backend.dart';
import '../../../../../fakes/fake_ash_tables_link.dart';

/// A [PersonFingerprintId] of [personId] as the Ash server stores it; the
/// adder is unreadable to the caller when [addedByIsVisible] is false.
class FingerprintIdRow implements ID, ToJson {
  final PersonFingerprintId fingerprintId;
  final String personId;
  final bool addedByIsVisible;

  @override
  String get id => fingerprintId.id;

  const FingerprintIdRow(
    this.fingerprintId, {
    required this.personId,
    this.addedByIsVisible = true,
  });

  @override
  Json toJson() => {
    'id': fingerprintId.id,
    'personId': personId,
    'employeeCode': fingerprintId.employeeCode,
    'addedAt': fingerprintId.addedAt.toUtc().toIso8601String(),
    'addedBy': fingerprintId.addedBy.uid,
    'addedByUser': addedByIsVisible
        ? {
            ...fingerprintId.addedBy.toJson(),
            'id': fingerprintId.addedBy.uid,
            '__typename': 'User',
          }
        : null,
  };
}

void main() {
  const personId = 'person-1';
  const otherPersonId = 'person-2';
  const manager = User(uid: 'manager-1', name: 'أمين الخدمة');

  final linked = PersonFingerprintId(
    id: 'fingerprint-1',
    employeeCode: '1042',
    addedAt: DateTime(2026, 11, 6, 9),
    addedBy: manager,
  );
  final linkedLater = PersonFingerprintId(
    id: 'fingerprint-2',
    employeeCode: '1043',
    addedAt: DateTime(2026, 11, 7, 9),
    addedBy: manager,
  );
  final ofOtherPerson = PersonFingerprintId(
    id: 'fingerprint-3',
    employeeCode: '2042',
    addedAt: DateTime(2026, 11, 6, 10),
    addedBy: manager,
  );

  FakeAshTable fingerprintIdsTable(Iterable<FingerprintIdRow> rows) =>
      FakeAshTable(
        typename: 'PersonFingerprintId',
        listRoot: 'personFingerprintIds',
        rows: rows,
        projectsSelections: true,
      );

  FakeAshBackend backendServing({
    Map<String, FakeAshMutation> mutations = const {},
  }) {
    final backend = FakeAshBackend([
      fingerprintIdsTable(const []),
    ], mutations: mutations);
    addTearDown(backend.dispose);

    return backend;
  }

  List<PersonFingerprintId> settledCodesOf(
    FakeAsync async,
    List<List<PersonFingerprintId>> emitted,
  ) {
    async.elapse(FakeAshBackend.settleTime);

    return emitted.last;
  }

  group('the fingerprint numbers of a person', () {
    test('arrive as the server holds them, oldest first', () {
      fakeAsync((async) {
        final backend = FakeAshBackend([
          fingerprintIdsTable([
            FingerprintIdRow(linkedLater, personId: personId),
            FingerprintIdRow(linked, personId: personId),
          ]),
        ]);
        final emitted = <List<PersonFingerprintId>>[];
        final subscription = backend.db.fingerprintIds
            .streamOfPerson(personId)
            .listen(emitted.add);

        expect(settledCodesOf(async, emitted), [linked, linkedLater]);

        unawaited(subscription.cancel());
        backend.dispose();
      });
    });

    test('leave out the numbers of other persons', () {
      fakeAsync((async) {
        final backend = FakeAshBackend([
          fingerprintIdsTable([
            FingerprintIdRow(linked, personId: personId),
            FingerprintIdRow(ofOtherPerson, personId: otherPersonId),
          ]),
        ]);
        final emitted = <List<PersonFingerprintId>>[];
        final subscription = backend.db.fingerprintIds
            .streamOfPerson(personId)
            .listen(emitted.add);

        expect(settledCodesOf(async, emitted), [linked]);

        unawaited(subscription.cancel());
        backend.dispose();
      });
    });

    test('follow the change feed', () {
      fakeAsync((async) {
        final table = fingerprintIdsTable([
          FingerprintIdRow(linked, personId: personId),
        ]);
        final backend = FakeAshBackend([table]);
        final emitted = <List<PersonFingerprintId>>[];
        final subscription = backend.db.fingerprintIds
            .streamOfPerson(personId)
            .listen(emitted.add);
        async.elapse(FakeAshBackend.settleTime);

        table.add(FingerprintIdRow(linkedLater, personId: personId));
        backend.announce();

        expect(settledCodesOf(async, emitted), [linked, linkedLater]);

        unawaited(subscription.cancel());
        backend.dispose();
      });
    });

    test('name no adder when the caller may not read that user', () {
      fakeAsync((async) {
        final backend = FakeAshBackend([
          fingerprintIdsTable([
            FingerprintIdRow(
              linked,
              personId: personId,
              addedByIsVisible: false,
            ),
          ]),
        ]);
        final emitted = <List<PersonFingerprintId>>[];
        final subscription = backend.db.fingerprintIds
            .streamOfPerson(personId)
            .listen(emitted.add);

        expect(settledCodesOf(async, emitted), [
          PersonFingerprintId(
            id: linked.id,
            employeeCode: linked.employeeCode,
            addedAt: linked.addedAt,
            addedBy: User(uid: manager.uid, name: ''),
          ),
        ]);

        unawaited(subscription.cancel());
        backend.dispose();
      });
    });
  });

  group('adding a fingerprint number', () {
    test('sends the person and the employee code', () async {
      final backend = backendServing(
        mutations: {
          'addPersonFingerprintId': (_) => {
            ...FingerprintIdRow(linked, personId: personId).toJson(),
            '__typename': 'PersonFingerprintId',
          },
        },
      );

      await backend.db.fingerprintIds.addEmployeeCode(
        personId: personId,
        employeeCode: '1042',
      );

      expect(backend.server.sentTo('addPersonFingerprintId').single.variables, {
        'input': {'personId': personId, 'employeeCode': '1042'},
      });
    });

    test('reports a code another person holds as already linked', () async {
      final backend = backendServing(
        mutations: {
          'addPersonFingerprintId': (_) =>
              throw const FakeAshRejection('fingerprint/employee-code-taken'),
        },
      );

      await expectLater(
        backend.db.fingerprintIds.addEmployeeCode(
          personId: personId,
          employeeCode: '1042',
        ),
        throwsA(
          isA<FingerprintEmployeeCodeAlreadyLinkedException>().having(
            (exception) => exception.employeeCode,
            'employeeCode',
            '1042',
          ),
        ),
      );
    });

    test('keeps any other rejection as the server error', () async {
      final backend = backendServing(
        mutations: {
          'addPersonFingerprintId': (_) =>
              throw const FakeAshRejection('forbidden'),
        },
      );

      await expectLater(
        backend.db.fingerprintIds.addEmployeeCode(
          personId: personId,
          employeeCode: '1042',
        ),
        throwsA(isA<BackendForbiddenException>()),
      );
    });
  });

  group('removing a fingerprint number', () {
    test('sends its id and completes once the server removes it', () async {
      final backend = backendServing(
        mutations: {
          'removePersonFingerprintId': (variables) => {
            'id': variables['id'],
            '__typename': 'PersonFingerprintId',
          },
        },
      );

      await backend.db.fingerprintIds.remove(linked.id);

      expect(
        backend.server.sentTo('removePersonFingerprintId').single.variables,
        {'id': linked.id},
      );
    });

    test('reports a number the server did not find, or refused to remove, '
        'as not removed', () async {
      for (final code in ['not_found', 'forbidden']) {
        final backend = backendServing(
          mutations: {
            'removePersonFingerprintId': (_) => throw FakeAshRejection(code),
          },
        );

        await expectLater(
          backend.db.fingerprintIds.remove(linked.id),
          throwsA(isA<FingerprintIdNotRemovedException>()),
          reason: code,
        );
      }
    });
  });
}
