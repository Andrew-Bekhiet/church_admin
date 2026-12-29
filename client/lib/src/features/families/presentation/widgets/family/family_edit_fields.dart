import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/contacts/presentation/widgets/phone_contacts_editor.dart';
import 'package:church_admin/src/features/entity_kit/domain/object_edit/object_edit_error.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_color_field.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_date_field.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_dropdown_field.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_multi_object_selection_field.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_single_object_selection_field.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_text_input.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/object_selection_preview_list.dart';
import 'package:church_admin/src/features/families/application/family_edit/family_form_controller.dart';
import 'package:church_admin/src/features/families/application/family_edit/family_relatives_cubit.dart';
import 'package:church_admin/src/features/families/domain/family_edit/family_relatives_load_state.dart';
import 'package:church_admin/src/features/families/domain/models/church.dart';
import 'package:church_admin/src/features/families/domain/models/family.dart';
import 'package:church_admin/src/features/families/domain/models/martial_status.dart';
import 'package:church_admin/src/features/maps/data/models/spatial.dart';
import 'package:church_admin/src/features/people/application/person_edit/person_metadata_catalog.dart';
import 'package:church_admin/src/features/places/presentation/widgets/address/address_form_section.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class FamilyEditFields extends StatelessWidget {
  final FamilyFormController form;
  final PersonMetadataCatalog metadata;
  final Future<Point?> Function(BuildContext) onChooseLocationOnMap;

  const FamilyEditFields({
    required this.form,
    required this.metadata,
    required this.onChooseLocationOnMap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).families;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AddressFormSection(
          form: form.address,
          onChooseLocationOnMap: onChooseLocationOnMap,
        ),
        PhoneContactsEditor(form: form.phones),
        AdvancedSingleObjectSelectionField<Church, ObjectEditError>(
          field: form.church,
          label: texts.familyFields.church,
          translateError: (error) =>
              Translations.of(context).entityKit.editError(error: error),
          listController: metadata.churches,
          onCreateCustom: metadata.createChurch,
          previewBuilder: (church) => Text(church.name),
        ),
        AdvancedDropdownField<MartialStatus, ObjectEditError>(
          field: form.status,
          label: texts.familyFields.status,
          options: MartialStatus.values,
          translateError: (error) =>
              Translations.of(context).entityKit.editError(error: error),
        ),
        ListenableBuilder(
          listenable: form.status,
          builder: (context, _) => form.isWidowed
              ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: AdvancedTextInput<ObjectEditError>(
                    key: FamilyEditFieldsKeys.deceasedSpouseName,
                    field: form.deceasedSpouseName,
                    translateError: (error) =>
                        Translations.of(context).entityKit
                            .editError(error: error),
                    labelText: texts.formFields.deceasedSpouseName,
                  ),
                )
              : AdvancedDateField<ObjectEditError>(
                  field: form.marriageDate,
                  label: texts.familyFields.marriageDate,
                  translateError: (error) =>
                      Translations.of(context).entityKit
                          .editError(error: error),
                ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: AdvancedTextInput<ObjectEditError>(
            field: form.notes,
            translateError: (error) =>
                Translations.of(context).entityKit.editError(error: error),
            labelText: texts.familyFields.notes,
            textInputAction: TextInputAction.newline,
            maxLines: null,
          ),
        ),
        AdvancedColorField<ObjectEditError>(
          field: form.color,
          translateError: (error) =>
              Translations.of(context).entityKit.editError(error: error),
        ),
        const Divider(),
        BlocBuilder<FamilyRelativesCubit, FamilyRelativesLoadState>(
          builder: (_, loadState) => switch (loadState) {
            FamilyRelativesLoading() => const LinearProgressIndicator(),
            FamilyRelativesLoaded() ||
            FamilyRelativesFailedToLoad() => const SizedBox.shrink(),
          },
        ),
        AdvancedMultiObjectSelectionField<Family, ObjectEditError>(
          key: FamilyEditFieldsKeys.parents,
          field: form.parents,
          label: texts.editFields.parentFamilies,
          translateError: (error) =>
              Translations.of(context).entityKit.editError(error: error),
          listController: form.familiesMatching,
          previewBuilder: ObjectSelectionPreviewList.new,
        ),
        AdvancedMultiObjectSelectionField<Family, ObjectEditError>(
          key: FamilyEditFieldsKeys.children,
          field: form.children,
          label: texts.editFields.childrenFamilies,
          translateError: (error) =>
              Translations.of(context).entityKit.editError(error: error),
          listController: form.familiesMatching,
          previewBuilder: ObjectSelectionPreviewList.new,
        ),
        AdvancedDateField<ObjectEditError>(
          field: form.lastVisit,
          label: texts.familyFields.lastVisit,
          clearable: false,
          withTime: true,
          translateError: (error) =>
              Translations.of(context).entityKit.editError(error: error),
        ),
        AdvancedDateField<ObjectEditError>(
          field: form.lastFatherVisit,
          label: texts.formFields.lastFatherVisit,
          clearable: false,
          withTime: true,
          translateError: (error) =>
              Translations.of(context).entityKit.editError(error: error),
        ),
      ],
    );
  }
}

abstract final class FamilyEditFieldsKeys extends WidgetKeys {
  static const Key deceasedSpouseName = ValueKey((
    FamilyEditFieldsKeys,
    #deceasedSpouseName,
  ));
  static const Key parents = ValueKey((FamilyEditFieldsKeys, #parents));
  static const Key children = ValueKey((FamilyEditFieldsKeys, #children));
}
