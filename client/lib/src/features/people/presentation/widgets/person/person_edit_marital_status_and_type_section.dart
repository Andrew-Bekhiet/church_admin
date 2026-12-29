import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/entity_kit/application/viewable_object_list_controller.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/gender.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/viewable_enum_with_id.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_single_object_selection_field.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/object_selection_dialog.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/object_selection_result.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/tappable_input_field.dart';
import 'package:church_admin/src/features/families/domain/models/martial_status.dart';
import 'package:church_admin/src/features/families/domain/models/person_type.dart';
import 'package:church_admin/src/features/people/application/person_edit/person_marital_status_and_type_form_controller.dart';
import 'package:church_admin/src/features/people/application/person_edit/person_metadata_catalog.dart';
import 'package:church_admin/src/features/people/domain/person_edit/person_edit_error.dart';
import 'package:material_ui/material_ui.dart';

class PersonEditMaritalStatusAndTypeSection extends StatelessWidget {
  final PersonMaritalStatusAndTypeFormController form;
  final PersonMetadataCatalog metadata;

  const PersonEditMaritalStatusAndTypeSection({
    required this.form,
    required this.metadata,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).people;
    final titleMedium = TextTheme.of(context).titleMedium;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: AdvancedFieldBuilder<Gender, PersonEditError>(
            field: form.gender,
            builder: (_, state, _) => InputDecorator(
              decoration: InputDecoration(
                labelText: texts.personFields.gender,
                enabled: !state.readOnly,
              ),
              child: RadioGroup<Gender>(
                groupValue: state.value,
                onChanged: (gender) {
                  if (gender == null) return;

                  form.gender.setValue(gender);
                },
                child: Row(
                  children: [
                    for (final gender in [Gender.male, Gender.female])
                      Expanded(
                        child: Row(
                          children: [
                            Radio<Gender>(
                              materialTapTargetSize:
                                  MaterialTapTargetSize.shrinkWrap,
                              value: gender,
                            ),
                            GestureDetector(
                              onTap: () => form.gender.setValue(gender),
                              child: Text(
                                gender.label,
                                key:
                                    PersonEditMaritalStatusAndTypeSectionKeys.genderLabelFor(
                                      gender,
                                    ),
                                style: titleMedium,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
        AdvancedFieldBuilder<MartialStatus?, PersonEditError>(
          field: form.martialStatus,
          builder: (context, state, _) => TappableInputField<MartialStatus?>(
            key: PersonEditMaritalStatusAndTypeSectionKeys.martialStatusField,
            value: state.value,
            isEmpty: false,
            focusNode: form.martialStatus.focusNode,
            decoration: InputDecoration(
              labelText: texts.personFields.martialStatus,
            ),
            onTap: state.readOnly ? null : () => _selectMartialStatus(context),
            child: Text(
              (state.value ?? MartialStatus.single).label,
              key: PersonEditMaritalStatusAndTypeSectionKeys.martialStatusValue,
            ),
          ),
        ),
        AdvancedSingleObjectSelectionField<PersonType, PersonEditError>(
          field: form.personType,
          label: texts.personFields.personType,
          translateError: (error) =>
              Translations.of(context).people.editError(error: error),
          listController: metadata.personTypes,
          onCreateCustom: metadata.createPersonType,
          previewBuilder: (personType) => Text(personType.name),
        ),
      ],
    );
  }

  Future<void> _selectMartialStatus(BuildContext context) async {
    final texts = Translations.of(context).people;
    final result =
        await showDialog<
          ObjectSelectionResult<ViewableEnumWithID<MartialStatus>>
        >(
          context: context,
          builder: (_) =>
              ObjectSelectionDialog<ViewableEnumWithID<MartialStatus>>(
                fieldLabel: texts.personFields.martialStatus,
                canCreateFromSearch: false,
                listController: (search) => ViewableObjectListController(
                  objectsPaginatableStream:
                      ViewableEnumWithID.createPaginatableStream(
                        MartialStatus.values,
                        search,
                      ),
                ),
              ),
        );

    if (form.isDisposed) return;

    switch (result) {
      case null || NewObjectNamed():
        return;

      case ObjectSelected(:final object):
        form.martialStatus.setValue(object.enumValue);
    }
  }
}

abstract final class PersonEditMaritalStatusAndTypeSectionKeys
    extends WidgetKeys {
  static const Key martialStatusField = ValueKey((
    PersonEditMaritalStatusAndTypeSectionKeys,
    #martialStatusField,
  ));
  static const Key martialStatusValue = ValueKey((
    PersonEditMaritalStatusAndTypeSectionKeys,
    #martialStatusValue,
  ));
  static Key genderLabelFor(Gender gender) => ValueKey((
    PersonEditMaritalStatusAndTypeSectionKeys,
    #genderLabelFor,
    gender,
  ));
}
