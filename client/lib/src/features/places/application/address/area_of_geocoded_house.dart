import 'package:church_admin/src/features/maps/data/models/spatial.dart';
import 'package:church_admin/src/features/places/domain/models/area.dart';

class AreaOfGeocodedHouse {
  final Area area;
  final Point location;

  const AreaOfGeocodedHouse({required this.area, required this.location});
}
