import 'dart:math' as math;

import 'package:church_admin/src/features/data_entry/domain/models/area.dart';
import 'package:church_admin/src/features/data_entry/domain/models/family.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:church_admin/src/features/data_entry/domain/models/store.dart';
import 'package:church_admin/src/features/data_entry/domain/models/street.dart';
import 'package:church_admin/src/features/maps/data/models/spatial.dart'
    show Point;
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

class MapCoordinatesCalculator {
  static LatLng central(Iterable<LatLng> geoCoordinates) {
    if (geoCoordinates.length == 1) {
      return geoCoordinates.single;
    }

    double x = 0;
    double y = 0;
    double z = 0;

    for (final geoCoordinate in geoCoordinates) {
      final latitude = geoCoordinate.latitudeInRad;
      final longitude = geoCoordinate.longitudeInRad;

      x += math.cos(latitude) * math.cos(longitude);
      y += math.cos(latitude) * math.sin(longitude);
      z += math.sin(latitude);
    }

    final total = geoCoordinates.length;

    x = x / total;
    y = y / total;
    z = z / total;

    final centralLongitude = math.atan2(y, x);
    final centralSquareRoot = math.sqrt(x * x + y * y);
    final centralLatitude = math.atan2(z, centralSquareRoot);

    return LatLng(
      radianToDeg(centralLatitude),
      radianToDeg(centralLongitude),
    );
  }

  static LatLng? ofGeolocated<T>(
    Iterable<T> items,
    Point? Function(T) geolocation,
  ) {
    final points = <LatLng>[
      for (final item in items)
        if (geolocation(item) case final point?)
          LatLng(point.latitude, point.longitude),
    ];

    if (points.isEmpty) {
      return null;
    }

    return central(points);
  }
}

LatLng getMapCenter({
  Set<Area> areas = const {},
  Set<Street> streets = const {},
  Set<Family> families = const {},
  Set<Store> stores = const {},
  Set<Person> persons = const {},
  Position? userLocation,
}) {
  if (userLocation != null) {
    return LatLng(
      userLocation.latitude,
      userLocation.longitude,
    );
  } else if (areas.where((o) => o.bounds != null).isNotEmpty) {
    return MapCoordinatesCalculator.central(
      areas
          .map((o) => o.bounds)
          .nonNulls
          .expand(
            (bounds) => bounds.coordinates.map(
              (e) => LatLng(e.latitude, e.longitude),
            ),
          ),
    );
  } else if (streets.where((o) => o.line != null).isNotEmpty) {
    return MapCoordinatesCalculator.central(
      streets
          .map((o) => o.line)
          .nonNulls
          .expand(
            (line) => line.coordinates.map(
              (e) => LatLng(e.latitude, e.longitude),
            ),
          ),
    );
  } else if (MapCoordinatesCalculator.ofGeolocated(
        families,
        (f) => f.geolocation,
      )
      case final center?) {
    return center;
  } else if (MapCoordinatesCalculator.ofGeolocated(
        stores,
        (s) => s.geolocation,
      )
      case final center?) {
    return center;
  } else if (MapCoordinatesCalculator.ofGeolocated(
        persons,
        (p) => p.geolocation,
      )
      case final center?) {
    return center;
  } else {
    return const LatLng(30.60109, 32.27371);
  }
}

Marker markerFromPoint(
  Point geolocation,
  Widget child, {
  Alignment? alignment,
}) {
  const markerSize = 50.0;

  return Marker(
    height: markerSize,
    width: markerSize,
    alignment: alignment ?? Alignment.topCenter,
    child: child,
    point: LatLng(
      geolocation.latitude,
      geolocation.longitude,
    ),
  );
}
