import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/tappable_form_field.dart';
import 'package:church_admin/src/features/maps/data/models/spatial.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class AddressLocationTapField extends StatelessWidget {
  final Point? geolocation;
  final bool enabled;
  final Future<void>? Function(FormFieldState<Point?>) onTap;

  const AddressLocationTapField({
    required this.geolocation,
    required this.enabled,
    required this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).places;
    final colorScheme = Theme.of(context).colorScheme;

    return TappableFormField<Point?>(
      key: ValueKey(geolocation),
      validator: (_) => null,
      decoration: (_, state) => InputDecoration(
        labelText: texts.addressFields.geolocation,
        errorText: state.errorText,
        suffixIcon: Icon(
          Symbols.location_on,
          color: geolocation != null ? colorScheme.primary : null,
        ),
        prefixIcon: state.value != null
            ? const Icon(Symbols.check_circle)
            : null,
        enabled: enabled,
      ),
      builder: (_, _) =>
          geolocation != null ? Text(texts.addressInputs.locationChosen) : null,
      initialValue: geolocation,
      onTap: enabled ? onTap : null,
    );
  }
}
