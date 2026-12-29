import 'package:auto_size_text/auto_size_text.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/places/domain/models/address.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class AddressApartmentDetailsRow extends StatelessWidget {
  final Address address;
  final bool enabled;
  final void Function(int) onStoreyNumberChanged;
  final void Function(int) onApartmentNumberChanged;
  final void Function(String?) onSpecialLandmarkChanged;
  final int textResetToken;

  const AddressApartmentDetailsRow({
    required this.address,
    required this.enabled,
    required this.onStoreyNumberChanged,
    required this.onApartmentNumberChanged,
    required this.onSpecialLandmarkChanged,
    this.textResetToken = 0,
    super.key,
  });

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
            child: TextFormField(
              key: ValueKey(textResetToken),
              initialValue: address.storeyNumber?.toString(),
              decoration: InputDecoration(
                label: AutoSizeText(
                  texts.addressFields.storeyNumber,
                  maxLines: 1,
                  minFontSize: 9,
                ),
              ),
              enabled: enabled,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                FilteringTextInputFormatter.singleLineFormatter,
              ],
              autovalidateMode: AutovalidateMode.onUserInteraction,
              validator: (value) =>
                  value != null &&
                      value.isNotEmpty &&
                      int.tryParse(value) == null
                  ? texts.fieldError(error: .invalidNumber)
                  : null,
              onChanged: (value) {
                final storeyNumber = int.tryParse(value);
                if (storeyNumber == null) {
                  return;
                }

                onStoreyNumberChanged(storeyNumber);
              },
            ),
          ),
          Expanded(
            key: AddressApartmentDetailsRowKeys.apartmentNumber,
            flex: 3,
            child: TextFormField(
              key: ValueKey(textResetToken),
              initialValue: address.apartmentNumber?.toString(),
              decoration: InputDecoration(
                label: AutoSizeText(
                  texts.addressFields.apartmentNumber,
                  maxLines: 1,
                  minFontSize: 9,
                ),
              ),
              enabled: enabled,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                FilteringTextInputFormatter.singleLineFormatter,
              ],
              autovalidateMode: AutovalidateMode.onUserInteraction,
              validator: (value) =>
                  value != null &&
                      value.isNotEmpty &&
                      int.tryParse(value) == null
                  ? texts.fieldError(error: .invalidNumber)
                  : null,
              onChanged: (value) {
                final apartmentNumber = int.tryParse(value);
                if (apartmentNumber == null) {
                  return;
                }

                onApartmentNumberChanged(apartmentNumber);
              },
            ),
          ),
          Expanded(
            flex: 5,
            child: TextFormField(
              key: ValueKey(textResetToken),
              initialValue: address.specialLandmark,
              decoration: InputDecoration(
                labelText: texts.addressFields.specialLandmark,
              ),
              enabled: enabled,
              onChanged: (value) =>
                  onSpecialLandmarkChanged(value.isEmpty ? null : value),
            ),
          ),
        ],
      ),
    );
  }
}

abstract final class AddressApartmentDetailsRowKeys extends WidgetKeys {
  static const Key apartmentNumber = ValueKey((
    AddressApartmentDetailsRowKeys,
    #apartmentNumber,
  ));
}
