import 'package:church_admin/src/features/data_entry/domain/models/street.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

class StreetsLayer extends StatelessWidget {
  final Set<Street> streets;
  const StreetsLayer({
    required this.streets,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return PolylineLayer(
      polylines: streets
          .where((s) => s.line?.coordinates.isNotEmpty ?? false)
          .map(
            (s) => Polyline(
              color: s.color?.withValues(alpha: 0.9) ?? Colors.transparent,
              strokeWidth: 2,
              points:
                  s.line?.coordinates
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
