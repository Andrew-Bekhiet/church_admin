import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_color_field.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_multi_object_selection_field.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_text_input.dart';
import 'package:church_admin/src/features/people/application/person_edit/person_hobbies_tags_and_notes_form_controller.dart';
import 'package:church_admin/src/features/people/application/person_edit/person_metadata_catalog.dart';
import 'package:church_admin/src/features/people/domain/models/hobby.dart';
import 'package:church_admin/src/features/people/domain/models/tag.dart';
import 'package:church_admin/src/features/people/domain/person_edit/person_edit_error.dart';
import 'package:church_admin/src/features/people/presentation/widgets/person/colored_object_chips.dart';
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
    final texts = Translations.of(context).people;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AdvancedMultiObjectSelectionField<Hobby, PersonEditError>(
          key: PersonEditHobbiesTagsAndNotesSectionKeys.hobbies,
          field: form.hobbies,
          label: texts.fields.hobbies,
          translateError: (error) =>
              Translations.of(context).people.editError(error: error),
          listController: metadata.hobbies,
          onCreateCustom: metadata.createHobby,
          previewBuilder: (hobbies) => ColoredObjectChips(
            key: PersonEditHobbiesTagsAndNotesSectionKeys.hobbyChips,
            objects: hobbies,
            emptyText: texts.personEditHobbiesTagsAndNotesSection.noHobbies,
          ),
        ),
        AdvancedMultiObjectSelectionField<Tag, PersonEditError>(
          field: form.tags,
          label: texts.fields.tags,
          translateError: (error) =>
              Translations.of(context).people.editError(error: error),
          listController: metadata.tags,
          onCreateCustom: metadata.createTag,
          previewBuilder: (tags) => ColoredObjectChips(
            objects: tags,
            emptyText: texts.personEditHobbiesTagsAndNotesSection.noTags,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: AdvancedTextInput<PersonEditError>(
            key: PersonEditHobbiesTagsAndNotesSectionKeys.notes,
            field: form.notes,
            translateError: (error) =>
                Translations.of(context).people.editError(error: error),
            labelText: texts.personFields.notes,
            textInputAction: TextInputAction.newline,
            keyboardType: TextInputType.multiline,
            maxLines: null,
          ),
        ),
        AdvancedColorField<PersonEditError>(
          field: color,
          translateError: (error) =>
              Translations.of(context).people.editError(error: error),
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
