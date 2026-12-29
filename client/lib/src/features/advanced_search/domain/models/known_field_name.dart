import 'package:church_admin/church_admin.dart';

enum KnownFieldName {
  id('id'),
  uid('uid'),
  name('name'),
  birthday('birthday');

  final String storedName;

  bool isNameOf(FieldMetadata field) => field.name == storedName;

  const KnownFieldName(this.storedName);
}
