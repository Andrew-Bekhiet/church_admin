import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/gender.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_checkbox_tile.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_single_object_selection_field.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_text_input.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/viewable_object_widget.dart';
import 'package:church_admin/src/features/families/domain/models/church.dart';
import 'package:church_admin/src/features/people/application/person_edit/person_church_and_spiritual_form_controller.dart';
import 'package:church_admin/src/features/people/application/person_edit/person_metadata_catalog.dart';
import 'package:church_admin/src/features/people/domain/models/father.dart';
import 'package:church_admin/src/features/people/domain/models/person_state.dart';
import 'package:church_admin/src/features/people/domain/models/shammas_level.dart';
import 'package:church_admin/src/features/people/domain/person_edit/person_edit_error.dart';
import 'package:material_ui/material_ui.dart';

class PersonEditChurchAndSpiritualSection extends StatelessWidget {
  static const double personStateColorSwatchSize = 50;
  static const ShapeBorder personStateColorSwatchShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(10)),
  );

  final PersonChurchAndSpiritualFormController form;
  final PersonMetadataCatalog metadata;
  final AdvancedFieldController<Gender, PersonEditError> gender;

  const PersonEditChurchAndSpiritualSection({
    required this.form,
    required this.metadata,
    required this.gender,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).people;

    return ListenableBuilder(
      listenable: Listenable.merge([form.isServant, form.isShammas, gender]),
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AdvancedSingleObjectSelectionField<Church, PersonEditError>(
            field: form.church,
            label: texts.personFields.church,
            translateError: (error) =>
                Translations.of(context).people.editError(error: error),
            listController: metadata.churches,
            onCreateCustom: metadata.createChurch,
            previewBuilder: (church) => Text(church.name),
          ),
          AdvancedSingleObjectSelectionField<Father, PersonEditError>(
            field: form.father,
            label: texts.fields.confessionFather,
            translateError: (error) =>
                Translations.of(context).people.editError(error: error),
            listController: metadata.fathers,
            onCreateCustom: metadata.createFather,
            previewBuilder: (father) => Text(father.name),
          ),
          AdvancedCheckboxTile<PersonEditError>(
            key: PersonEditChurchAndSpiritualSectionKeys.isServant,
            field: form.isServant,
            title: texts.personFields.isServant,
          ),
          if (form.isServant.fieldValue) ...[
            AdvancedSingleObjectSelectionField<Church, PersonEditError>(
              key: PersonEditChurchAndSpiritualSectionKeys.servingChurch,
              field: form.servingChurch,
              label: texts.personFields.servingChurch,
              translateError: (error) =>
                  Translations.of(context).people.editError(error: error),
              listController: metadata.churches,
              onCreateCustom: metadata.createChurch,
              previewBuilder: (church) => Text(church.name),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: AdvancedTextInput<PersonEditError>(
                key: PersonEditChurchAndSpiritualSectionKeys.serviceType,
                field: form.serviceType,
                translateError: (error) =>
                    Translations.of(context).people.editError(error: error),
                labelText: texts.personFields.serviceType,
              ),
            ),
          ],
          if (gender.fieldValue.canBeShammas) ...[
            AdvancedCheckboxTile<PersonEditError>(
              key: PersonEditChurchAndSpiritualSectionKeys.isShammas,
              field: form.isShammas,
              title: texts.personFields.isShammas,
            ),
            if (form.isShammas.fieldValue)
              AdvancedSingleObjectSelectionField<ShammasLevel, PersonEditError>(
                key: PersonEditChurchAndSpiritualSectionKeys.shammasLevel,
                field: form.shammasLevel,
                label: texts.personFields.shammasLevel,
                translateError: (error) =>
                    Translations.of(context).people.editError(error: error),
                listController: metadata.shammasLevels,
                clearable: false,
                previewBuilder: (level) => Text(level.name),
              ),
          ],
          AdvancedSingleObjectSelectionField<PersonState, PersonEditError>(
            field: form.state,
            label: texts.personFields.state,
            translateError: (error) =>
                Translations.of(context).people.editError(error: error),
            listController: metadata.personStates,
            previewBuilder: (personState) => IgnorePointer(
              child: ViewableObjectWidget(
                personState,
                wrapInCard: false,
                isDense: true,
                forceShowSecondLine: false,
                trailing: switch (personState.color) {
                  final color? => DecoratedBox(
                    decoration: ShapeDecoration(
                      color: color,
                      shape: personStateColorSwatchShape,
                    ),
                    child: const SizedBox.square(
                      dimension: personStateColorSwatchSize,
                    ),
                  ),
                  null => null,
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

abstract final class PersonEditChurchAndSpiritualSectionKeys
    extends WidgetKeys {
  static const Key isServant = ValueKey((
    PersonEditChurchAndSpiritualSectionKeys,
    #isServant,
  ));
  static const Key servingChurch = ValueKey((
    PersonEditChurchAndSpiritualSectionKeys,
    #servingChurch,
  ));
  static const Key serviceType = ValueKey((
    PersonEditChurchAndSpiritualSectionKeys,
    #serviceType,
  ));
  static const Key isShammas = ValueKey((
    PersonEditChurchAndSpiritualSectionKeys,
    #isShammas,
  ));
  static const Key shammasLevel = ValueKey((
    PersonEditChurchAndSpiritualSectionKeys,
    #shammasLevel,
  ));
}
