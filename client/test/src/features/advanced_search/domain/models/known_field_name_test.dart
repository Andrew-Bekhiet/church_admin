import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('KnownFieldName', () {
    final fields = PersonFields();

    test('names the stored fields of a queryable type', () {
      expect(KnownFieldName.id.isNameOf(fields.id), isTrue);
      expect(KnownFieldName.uid.isNameOf(fields.uid), isTrue);
      expect(KnownFieldName.name.isNameOf(fields.name), isTrue);
      expect(KnownFieldName.birthday.isNameOf(fields.birthday), isTrue);
    });

    test('does not name another field', () {
      expect(KnownFieldName.birthday.isNameOf(fields.birthdate), isFalse);
      expect(KnownFieldName.id.isNameOf(fields.name), isFalse);
    });
  });
}
