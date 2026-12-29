import 'package:church_admin/src/features/data_entry/domain/models/street.dart';
import 'package:church_admin/src/features/maps/data/models/persons_geolocations_response.dart';
import 'package:church_admin/src/features/maps/data/models/spatial.dart'
    show Line;
import 'package:church_admin/src/features/maps/domain/models/geomap_options.dart';
import 'package:church_admin/src/features/maps/presentation/widgets/edit_object_points_map.dart';
import 'package:material_ui/material_ui.dart';

class EditStreetLineMap extends StatelessWidget {
  final Street initialStreet;
  final GeomapOptions geomapOptions;
  final void Function(Street) onSaved;

  const EditStreetLineMap({
    required this.geomapOptions,
    required this.initialStreet,
    required this.onSaved,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return EditObjectPointsMap(
      overrideResponseObjects: (response, resultStreetStream) {
        return resultStreetStream.map(
          (resultStreetValue) =>
              (response ?? const PersonsGeolocationsResponse()).copyWith(
                streets: {
                  ...response?.streets.where(
                        (s) => s.id != resultStreetValue.id,
                      ) ??
                      {},
                  resultStreetValue,
                },
              ),
        );
      },
      initialObject: initialStreet,
      geomapOptions: geomapOptions,
      getObjectPoints: (street) => street.line?.coordinates,
      onSaved: onSaved,
      onModify: (newCoords, resultStreet) {
        return resultStreet.copyWith(
          line: Line(newCoords),
        );
      },
    );
  }
}
