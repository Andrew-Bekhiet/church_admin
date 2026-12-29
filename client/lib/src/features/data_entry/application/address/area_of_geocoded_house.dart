import 'package:church_admin/src/features/data_entry/domain/models/area.dart';
import 'package:church_admin/src/features/maps/data/models/spatial.dart';

class AreaOfGeocodedHouse {
  final Area area;
  final Point location;

  const AreaOfGeocodedHouse({required this.area, required this.location});
}
