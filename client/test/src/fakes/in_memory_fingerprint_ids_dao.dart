import 'package:church_admin/src/core/services/database/gql_definintions/fingerprint_ids_dao.dart';
import 'package:church_admin/src/features/fingerprint_attendance/domain/models/person_fingerprint_id.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rxdart/rxdart.dart';

/// The fingerprint numbers of each person, as the server keeps them.
class InMemoryFingerprintIdsDAO extends Fake implements FingerprintIdsDAO {
  final bool isAnsweringLoads;
  final BehaviorSubject<Map<String, List<PersonFingerprintId>>> _ids;

  InMemoryFingerprintIdsDAO({
    Map<String, List<PersonFingerprintId>> idsByPersonId = const {},
    this.isAnsweringLoads = true,
  }) : _ids = BehaviorSubject.seeded(idsByPersonId);

  List<String> employeeCodesOf(String personId) => [
    for (final fingerprintId in _idsOf(personId)) fingerprintId.employeeCode,
  ];

  @override
  Stream<List<PersonFingerprintId>> streamOfPerson(String personId) =>
      isAnsweringLoads ? _ids.map((_) => _idsOf(personId)) : NeverStream();

  @override
  Future<void> addEmployeeCode({
    required String personId,
    required String employeeCode,
  }) async => _ids.add({
    ..._ids.value,
    personId: [
      ..._idsOf(personId),
      PersonFingerprintId(
        id: 'fingerprint-$employeeCode',
        employeeCode: employeeCode,
        addedAt: DateTime.utc(2026),
        addedBy: const User(uid: 'adder-id', name: 'Adder'),
      ),
    ],
  });

  @override
  Future<void> remove(String fingerprintId) async => _ids.add({
    for (final MapEntry(key: personId, value: ids) in _ids.value.entries)
      personId: [
        for (final id in ids)
          if (id.id != fingerprintId) id,
      ],
  });

  List<PersonFingerprintId> _idsOf(String personId) =>
      _ids.value[personId] ?? const [];

  Future<void> dispose() => _ids.close();
}
