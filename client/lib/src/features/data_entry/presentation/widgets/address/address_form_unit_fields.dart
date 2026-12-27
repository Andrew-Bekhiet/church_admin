import 'package:auto_size_text/auto_size_text.dart';
import 'package:church_admin/src/features/data_entry/application/address/address_form_controller.dart';
import 'package:church_admin/src/features/data_entry/domain/address/address_field_error.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_text_input.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class AddressFormUnitFields extends StatelessWidget {
  final AddressFormController form;

  const AddressFormUnitFields({required this.form, super.key});

  @override
  Widget build(BuildContext context) {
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
              translateError: AddressFieldError.messageOf,
              label: const AutoSizeText(
                'رقم الدور',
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
              translateError: AddressFieldError.messageOf,
              label: const AutoSizeText(
                'رقم الشقة',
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
              translateError: AddressFieldError.messageOf,
              labelText: 'علامة مميزة',
            ),
          ),
        ],
      ),
    );
  }
}
