import 'package:church_admin/src/features/maps/domain/models/geomap_options.dart';
import 'package:church_admin/src/features/maps/presentation/widgets/view_geodata_map.dart';
import 'package:material_ui/material_ui.dart';

class VisitsMapScreen extends StatelessWidget {
  const VisitsMapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ViewGeodataMap(
      initialGeomapOptions: GeomapOptions(
        layers: GeoMapLayer.values.toSet(),
      ),
    );
  }
}
