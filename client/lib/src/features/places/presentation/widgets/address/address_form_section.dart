import 'dart:async';

import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/tappable_input_field.dart';
import 'package:church_admin/src/features/maps/data/models/spatial.dart';
import 'package:church_admin/src/features/places/application/address/address_form_controller.dart';
import 'package:church_admin/src/features/places/domain/address/address_field_error.dart';
import 'package:church_admin/src/features/places/domain/address/address_suggestion.dart';
import 'package:church_admin/src/features/places/presentation/widgets/address/address_form_place_fields.dart';
import 'package:church_admin/src/features/places/presentation/widgets/address/address_form_unit_fields.dart';
import 'package:church_admin/src/features/places/presentation/widgets/address/address_preview.dart';
import 'package:church_admin/src/features/places/presentation/widgets/address/location_update_reminder_card.dart';
import 'package:church_admin/src/features/places/presentation/widgets/address/suggested_address_card.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class AddressFormSection extends StatelessWidget {
  final AddressFormController form;
  final String? label;
  final Future<Point?> Function(BuildContext) onChooseLocationOnMap;

  const AddressFormSection({
    required this.form,
    required this.onChooseLocationOnMap,
    this.label,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).places;
    final colorScheme = ColorScheme.of(context);

    return AdvancedFieldBuilder<Point?, AddressFieldError>(
      field: form.geolocation,
      builder: (_, state, child) => InputDecorator(
        decoration: InputDecoration(
          labelText: label ?? texts.addressForm.title,
          enabled: !state.readOnly,
        ),
        child: child,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AdvancedFieldBuilder<Point?, AddressFieldError>(
            field: form.geolocation,
            builder: (context, state, _) {
              final location = state.value;

              return TappableInputField<Point?>(
                key: AddressFormSectionKeys.location,
                value: location,
                isEmpty: location == null,
                focusNode: form.geolocation.focusNode,
                decoration: InputDecoration(
                  labelText: texts.addressFields.geolocation,
                  suffixIcon: Icon(
                    Symbols.location_on,
                    color: location != null ? colorScheme.primary : null,
                  ),
                  prefixIcon: location != null
                      ? const Icon(Symbols.check_circle)
                      : null,
                ),
                onTap: state.readOnly
                    ? null
                    : () => _chooseLocationOnMap(context, form.useLocation),
                child: location == null
                    ? null
                    : Text(
                        texts.addressInputs.locationChosen,
                        key: AddressFormSectionKeys.locationChosen,
                      ),
              );
            },
          ),
          ValueListenableBuilder<AddressSuggestion>(
            valueListenable: form.suggestion,
            builder: (_, suggestion, _) => SuggestedAddressCard(
              suggestedAddress: switch (suggestion) {
                AddressSuggested(:final address) => address,
                NoAddressSuggestion() => null,
              },
              onUseSuggestion: form.useSuggestedAddress,
            ),
          ),
          AddressFormPlaceFields(form: form),
          AddressFormUnitFields(form: form),
          AdvancedFieldBuilder<Point?, AddressFieldError>(
            field: form.geolocation,
            builder: (_, state, _) => ListenableBuilder(
              listenable: form.staleLocationInputsChanged,
              builder: (context, _) => LocationUpdateReminderCard(
                isShown:
                    !state.readOnly && form.hasPlaceChangedWithStaleLocation,
                onUpdateLocation: () => unawaited(
                  _chooseLocationOnMap(
                    context,
                    form.updateLocationFromStaleReminder,
                  ),
                ),
                onKeepLocation: form.confirmAddressNotStale,
              ),
            ),
          ),
          ListenableBuilder(
            listenable: form.onValuesChanged,
            builder: (_, _) => AddressPreview(address: form.toAddress()),
          ),
        ],
      ),
    );
  }

  Future<void> _chooseLocationOnMap(
    BuildContext context,
    Future<void> Function(Point location) useChosenLocation,
  ) async {
    final location = await onChooseLocationOnMap(context);

    if (location != null) unawaited(useChosenLocation(location));
  }
}

abstract final class AddressFormSectionKeys extends WidgetKeys {
  static const Key location = ValueKey((AddressFormSectionKeys, #location));
  static const Key locationChosen = ValueKey((
    AddressFormSectionKeys,
    #locationChosen,
  ));
}
