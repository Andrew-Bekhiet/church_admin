import 'package:church_admin/src/features/data_entry/domain/models/address.dart';
import 'package:church_admin/src/features/data_entry/domain/models/store.dart';
import 'package:church_admin/src/features/maps/domain/models/geomap_options.dart';
import 'package:church_admin/src/features/maps/presentation/widgets/edit_object_location_map.dart';
import 'package:material_ui/material_ui.dart';

class EditStoreLocationMap extends StatelessWidget {
  final Store initialStore;
  final GeomapOptions geomapOptions;
  final void Function(Store) onSaved;

  const EditStoreLocationMap({
    required this.geomapOptions,
    required this.initialStore,
    required this.onSaved,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return EditObjectLocationMap(
      onSaved: onSaved,
      initialObject: initialStore,
      getLocation: (s) => s.geolocation,
      copyWithNewLocation: (s, l) => s.copyWith(
        address: s.address?.copyWith(geolocation: l) ?? Address(geolocation: l),
      ),
      geomapOptions: geomapOptions,
    );
  }
}
