import 'package:church_admin/src/features/data_entry/domain/models/address.dart';
import 'package:church_admin/src/features/data_entry/domain/models/family.dart';
import 'package:church_admin/src/features/maps/domain/models/geomap_options.dart';
import 'package:church_admin/src/features/maps/presentation/widgets/edit_object_location_map.dart';
import 'package:material_ui/material_ui.dart';

class EditFamilyLocationMap extends StatelessWidget {
  final Family initialFamily;
  final GeomapOptions geomapOptions;
  final void Function(Family) onSaved;

  const EditFamilyLocationMap({
    required this.geomapOptions,
    required this.initialFamily,
    required this.onSaved,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return EditObjectLocationMap(
      showSetToCurrentLocation: true,
      onSaved: onSaved,
      initialObject: initialFamily,
      getLocation: (f) => f.geolocation,
      copyWithNewLocation: (f, l) => f.copyWith(
        address: f.address?.copyWith(geolocation: l) ?? Address(geolocation: l),
      ),
      geomapOptions: geomapOptions,
    );
  }
}
