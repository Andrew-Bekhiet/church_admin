import 'package:auto_size_text/auto_size_text.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_text_input.dart';
import 'package:church_admin/src/features/places/application/address/address_form_controller.dart';
import 'package:church_admin/src/features/places/domain/address/address_field_error.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class AddressFormUnitFields extends StatelessWidget {
  final AddressFormController form;

  const AddressFormUnitFields({required this.form, super.key});

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).places;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 16,
        children: [
          Expanded(
            flex: 3,
            child: AdvancedTextInput<AddressFieldError>(
              field: form.storeyNumber,
              translateError: (error) =>
                  Translations.of(context).places.fieldError(error: error),
              label: AutoSizeText(
                texts.addressFields.storeyNumber,
                maxLines: 1,
                minFontSize: 9,
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            ),
          ),
          Expanded(
            flex: 3,
            child: AdvancedTextInput<AddressFieldError>(
              field: form.apartmentNumber,
              translateError: (error) =>
                  Translations.of(context).places.fieldError(error: error),
              label: AutoSizeText(
                texts.addressFields.apartmentNumber,
                maxLines: 1,
                minFontSize: 9,
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            ),
          ),
          Expanded(
            flex: 5,
            child: AdvancedTextInput<AddressFieldError>(
              field: form.specialLandmark,
              translateError: (error) =>
                  Translations.of(context).places.fieldError(error: error),
              labelText: texts.addressFields.specialLandmark,
            ),
          ),
        ],
      ),
    );
  }
}
