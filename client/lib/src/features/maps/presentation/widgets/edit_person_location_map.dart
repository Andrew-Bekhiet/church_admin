import 'package:church_admin/src/features/data_entry/domain/models/address.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:church_admin/src/features/maps/domain/models/geomap_options.dart';
import 'package:church_admin/src/features/maps/presentation/widgets/edit_object_location_map.dart';
import 'package:material_ui/material_ui.dart';

class EditPersonLocationMap extends StatelessWidget {
  final Person initialPerson;
  final void Function(Person) onSaved;

  const EditPersonLocationMap({
    required this.initialPerson,
    required this.onSaved,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return EditObjectLocationMap<Person>(
      showSetToCurrentLocation: true,
      onSaved: onSaved,
      initialObject: initialPerson,
      getLocation: (p) => p.geolocation,
      copyWithNewLocation: (p, l) => p.copyWith(
        address: p.address?.copyWith(geolocation: l) ?? Address(geolocation: l),
      ),
      geomapOptions: GeomapOptions(
        layers: const {
          GeoMapLayer.areas,
          GeoMapLayer.families,
          GeoMapLayer.streets,
        },
      ),
    );
  }
}
