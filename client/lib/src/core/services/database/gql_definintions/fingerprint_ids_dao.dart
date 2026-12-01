import 'package:church_admin/church_admin.dart';

class FingerprintIdsDAO {
  static final UnsupportedError _notOnAshYet = UnsupportedError(
    'The Ash backend does not serve fingerprint IDs yet',
  );

  const FingerprintIdsDAO();

  Stream<List<PersonFingerprintId>> streamOfPerson(String personId) =>
      Stream.error(_notOnAshYet);

  Future<void> addEmployeeCode({
    required String personId,
    required String employeeCode,
  }) => Future.error(_notOnAshYet);

  Future<void> remove(String fingerprintId) => Future.error(_notOnAshYet);
}
