import 'package:church_admin/src/features/people/domain/models/person.dart';

abstract interface class PersonFormSection {
  Person editedVersionOf(Person person);
}
