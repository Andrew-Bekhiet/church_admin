import 'package:church_admin/src/features/maps/data/models/persons_geolocations_response.dart';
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
