import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/data_entry/application/person_edit/person_hobbies_tags_and_notes_form_controller.dart';
import 'package:church_admin/src/features/data_entry/application/person_edit/person_metadata_catalog.dart';
import 'package:church_admin/src/features/data_entry/domain/models/hobby.dart';
import 'package:church_admin/src/features/data_entry/domain/models/tag.dart';
import 'package:church_admin/src/features/data_entry/domain/person_edit/person_edit_error.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/form_fields/advanced_color_field.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/form_fields/advanced_multi_object_selection_field.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/form_fields/advanced_text_input.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/person/colored_object_chips.dart';
import 'package:material_ui/material_ui.dart';

class PersonEditHobbiesTagsAndNotesSection extends StatelessWidget {
  final PersonHobbiesTagsAndNotesFormController form;
  final AdvancedFieldController<Color?, PersonEditError> color;
  final PersonMetadataCatalog metadata;

  const PersonEditHobbiesTagsAndNotesSection({
    required this.form,
    required this.color,
    required this.metadata,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AdvancedMultiObjectSelectionField<Hobby, PersonEditError>(
          key: PersonEditHobbiesTagsAndNotesSectionKeys.hobbies,
          field: form.hobbies,
          label: 'الهوايات',
          translateError: PersonEditError.messageOf,
          listController: metadata.hobbies,
          onCreateCustom: metadata.createHobby,
          previewBuilder: (hobbies) => ColoredObjectChips(
            key: PersonEditHobbiesTagsAndNotesSectionKeys.hobbyChips,
            objects: hobbies,
            emptyText: 'لا يوجد هوايات',
          ),
        ),
        AdvancedMultiObjectSelectionField<Tag, PersonEditError>(
          field: form.tags,
          label: 'الشارات',
          translateError: PersonEditError.messageOf,
          listController: metadata.tags,
          onCreateCustom: metadata.createTag,
          previewBuilder: (tags) =>
              ColoredObjectChips(objects: tags, emptyText: 'لا يوجد شارات'),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: AdvancedTextInput<PersonEditError>(
            key: PersonEditHobbiesTagsAndNotesSectionKeys.notes,
            field: form.notes,
            translateError: PersonEditError.messageOf,
            labelText: 'ملاحظات',
            textInputAction: TextInputAction.newline,
            keyboardType: TextInputType.multiline,
            maxLines: null,
          ),
        ),
        AdvancedColorField<PersonEditError>(
          field: color,
          translateError: PersonEditError.messageOf,
        ),
      ],
    );
  }
}

abstract final class PersonEditHobbiesTagsAndNotesSectionKeys
    extends WidgetKeys {
  static const Key hobbies = ValueKey((
    PersonEditHobbiesTagsAndNotesSectionKeys,
    #hobbies,
  ));
  static const Key hobbyChips = ValueKey((
    PersonEditHobbiesTagsAndNotesSectionKeys,
    #hobbyChips,
  ));
  static const Key notes = ValueKey((
    PersonEditHobbiesTagsAndNotesSectionKeys,
    #notes,
  ));
}
