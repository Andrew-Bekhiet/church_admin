import 'package:church_admin/church_admin.dart';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

@immutable
class MapStreamResponse {
  final Position? location;
  final PersonsGeolocationsResponse? personsGeolocationsResponse;

  const MapStreamResponse(
    this.location,
    this.personsGeolocationsResponse,
  );
}
