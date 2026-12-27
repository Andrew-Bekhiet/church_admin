import 'package:church_admin/src/features/data_entry/domain/models/person.dart';

abstract interface class PersonFormSection {
  Person editedVersionOf(Person person);
}
