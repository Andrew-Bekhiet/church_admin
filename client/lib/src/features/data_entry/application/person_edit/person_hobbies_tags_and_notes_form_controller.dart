import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/src/features/data_entry/application/person_edit/person_form_section.dart';
import 'package:church_admin/src/features/data_entry/application/person_edit/person_form_values.dart';
import 'package:church_admin/src/features/data_entry/domain/models/hobby.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:church_admin/src/features/data_entry/domain/models/tag.dart';
import 'package:church_admin/src/features/data_entry/domain/person_edit/person_edit_error.dart';

class PersonHobbiesTagsAndNotesFormController extends AdvancedFormController
    implements PersonFormSection {
  final Person _person;

  late final hobbies = AdvancedFieldController<Set<Hobby>, PersonEditError>(
    initialValue: _person.hobbies?.toSet() ?? const {},
  );
  late final tags = AdvancedFieldController<Set<Tag>, PersonEditError>(
    initialValue: _person.tags?.toSet() ?? const {},
  );
  late final notes = AdvancedTextFieldController<PersonEditError>(
    initialValue: _person.notes ?? '',
  );

  PersonHobbiesTagsAndNotesFormController({required this._person})
    : super(debugName: 'hobbiesTagsAndNotes') {
    registerFields([hobbies, tags, notes]);
  }

  @override
  Person editedVersionOf(Person person) => person.copyWith(
    hobbies: PersonFormValues.listOf(_person.hobbies, hobbies.fieldValue),
    tags: PersonFormValues.listOf(_person.tags, tags.fieldValue),
    notes: PersonFormValues.optionalText(_person.notes, notes.fieldValue),
  );
}
