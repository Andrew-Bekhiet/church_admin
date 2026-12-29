import 'package:church_admin/src/features/data_entry/domain/models/area.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

class AreasLayer extends StatelessWidget {
  final Set<Area> areas;
  const AreasLayer({
    required this.areas,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return PolygonLayer(
      polygons: areas
          .where((a) => a.bounds?.coordinates.isNotEmpty ?? false)
          .map(
            (a) => Polygon(
              rotateLabel: true,
              label: a.name,
              labelStyle: TextStyle(
                color: Colors.black,
                fontSize: 21,
                shadows: [
                  Shadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    offset: const Offset(4, 3),
                    blurRadius: 1.5,
                  ),
                ],
              ),
              color: a.color?.withValues(alpha: 0.2) ?? Colors.transparent,
              borderStrokeWidth: 3,
              borderColor: a.color ?? Colors.black54,
              points:
                  a.bounds?.coordinates
                      .map(
                        (e) => LatLng(e.latitude, e.longitude),
                      )
                      .toList() ??
                  [],
            ),
          )
          .toList(),
    );
  }
}
