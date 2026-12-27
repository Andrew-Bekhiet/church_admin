import 'package:auto_size_text/auto_size_text.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_single_object_selection_field.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_text_input.dart';
import 'package:church_admin/src/features/places/application/address/address_form_controller.dart';
import 'package:church_admin/src/features/places/domain/address/address_field_error.dart';
import 'package:church_admin/src/features/places/domain/models/address.dart';
import 'package:church_admin/src/features/places/domain/models/area.dart';
import 'package:church_admin/src/features/places/domain/models/district.dart';
import 'package:church_admin/src/features/places/domain/models/street.dart';
import 'package:material_ui/material_ui.dart';

class AddressFormPlaceFields extends StatelessWidget {
  final AddressFormController form;

  const AddressFormPlaceFields({required this.form, super.key});

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).places;
    final keyboardThatCanSwitchToLetters = switch (Theme.of(
      context,
    ).platform) {
      TargetPlatform.iOS => const TextInputType.numberWithOptions(signed: true),
      _ => TextInputType.text,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AdvancedSingleObjectSelectionField<District, AddressFieldError>(
          key: AddressFormPlaceFieldsKeys.district,
          field: form.district,
          label: texts.addressFields.district,
          translateError: (error) =>
              Translations.of(context).places.fieldError(error: error),
          listController: form.districtListController,
          onCreateCustom: form.createDistrictNamed,
          previewBuilder: (district) => Text(district.name),
        ),
        AdvancedSingleObjectSelectionField<Street, AddressFieldError>(
          key: AddressFormPlaceFieldsKeys.street,
          field: form.street,
          label: texts.addressInputs.mainStreet,
          translateError: (error) =>
              Translations.of(context).places.fieldError(error: error),
          listController: form.streetListController,
          onChanged: form.chooseStreet,
          previewBuilder: (street) => Text(street.name),
        ),
        AdvancedSingleObjectSelectionField<Area, AddressFieldError>(
          key: AddressFormPlaceFieldsKeys.area,
          field: form.area,
          label: texts.viewStore.area,
          translateError: (error) =>
              Translations.of(context).places.fieldError(error: error),
          listController: form.areaListController,
          previewBuilder: (area) =>
              Text(area.name, key: AddressFormPlaceFieldsKeys.areaValue),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 16,
            children: [
              Expanded(
                flex: 3,
                child: AdvancedTextInput<AddressFieldError>(
                  field: form.substreetName,
                  translateError: (error) =>
                      Translations.of(context).places.fieldError(error: error),
                  labelText: texts.addressFields.substreetName,
                ),
              ),
              Expanded(
                key: AddressFormPlaceFieldsKeys.houseCode,
                flex: 2,
                child: AdvancedTextInput<AddressFieldError>(
                  field: form.houseCode,
                  translateError: (error) =>
                      Translations.of(context).places.fieldError(error: error),
                  label: AutoSizeText(
                    texts.addressFields.houseCode,
                    maxLines: 1,
                    minFontSize: 9,
                  ),
                  keyboardType: keyboardThatCanSwitchToLetters,
                  maxLength: Address.houseCodeMaxLength,
                  counterText: '',
                  errorMaxLines: 2,
                  onChanged: form.houseCodeTyped,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

abstract final class AddressFormPlaceFieldsKeys extends WidgetKeys {
  static const Key district = ValueKey((AddressFormPlaceFieldsKeys, #district));
  static const Key street = ValueKey((AddressFormPlaceFieldsKeys, #street));
  static const Key area = ValueKey((AddressFormPlaceFieldsKeys, #area));
  static const Key areaValue = ValueKey((
    AddressFormPlaceFieldsKeys,
    #areaValue,
  ));
  static const Key houseCode = ValueKey((
    AddressFormPlaceFieldsKeys,
    #houseCode,
  ));
}
