import 'dart:async';

import 'package:church_admin/src/features/maps/data/models/spatial.dart';
import 'package:church_admin/src/features/places/application/geocoding/geocoder.dart';
import 'package:church_admin/src/features/places/domain/models/address.dart';
import 'package:church_admin/src/features/places/domain/models/street.dart';

class FakeGeocoder implements Geocoder {
  Address? addressUnderEveryLocation;
  final gatesByLocation = <Point, Completer<void>>{};
  Point? locationOfEveryAddress;
  final locationsByPlaceName = <String, Point>{};
  Object? locationFailure;
  Completer<void>? locationGate;
  int locationRequestCount = 0;

  @override
  Future<Address?> addressAt(Point location) async {
    await gatesByLocation[location]?.future;

    return addressUnderEveryLocation;
  }

  @override
  Future<Point?> locationFromStreetAddress({
    required String houseCode,
    required Street street,
    required String countryIsoCode,
  }) async {
    locationRequestCount++;
    await locationGate?.future;
    if (locationFailure case final failure?) throw failure;

    return locationOfEveryAddress;
  }

  @override
  Future<Point?> locationOfPlace(String placeName) async =>
      locationsByPlaceName[placeName];
}
