import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:equatable/equatable.dart';

sealed class Spatial extends Equatable {
  const Spatial();
}

class Line extends Spatial {
  final List<Point> coordinates;

  @override
  List<Object?> get props => coordinates;

  const Line(this.coordinates);

  Line.fromJson(Json json)
    : this(
        (json['coordinates'] as List)
            .cast<List<dynamic>>()
            .map((p) => Point(p[1] as double, p.first as double))
            .toList(),
      );

  Json? asPostGISLineString() {
    if (coordinates.isEmpty) return null;

    return {
      'type': 'LineString',
      'coordinates': coordinates.map((p) => [p.longitude, p.latitude]).toList(),
    };
  }

  String asWKT() =>
      'LINESTRING(${coordinates.map((p) => '${p.longitude} ${p.latitude}').join(', ')})';

  @override
  String toString() => coordinates.map((p) => p.toString()).join(', ');
}

Json? lineToJson(Line? data) => data?.asPostGISLineString();
Line? lineFromJson(dynamic data) =>
    data == null ? null : Line.fromJson(data as Json);

class Point extends Spatial {
  static Point? tryParse(Object? latitude, Object? longitude) {
    double? coordinate(Object? value) => switch (value) {
      final num number => number.toDouble(),
      final String text => double.tryParse(text),
      _ => null,
    };

    return switch ((coordinate(latitude), coordinate(longitude))) {
      (final parsedLatitude?, final parsedLongitude?)
          when parsedLatitude.isFinite && parsedLongitude.isFinite =>
        Point(parsedLatitude, parsedLongitude),
      _ => null,
    };
  }

  final double latitude;
  final double longitude;

  @override
  List<Object?> get props => [longitude, latitude];

  const Point(this.latitude, this.longitude);
  Point.fromJson(Json json)
    : this(
        (json['coordinates'] as List)[1] as double,
        (json['coordinates'] as List).first as double,
      );

  Json toPostGISJson() {
    return {
      'type': 'Point',
      'coordinates': [longitude, latitude],
    };
  }

  String asWKT() => 'POINT($longitude $latitude)';

  @override
  String toString() => '$latitude, $longitude';
}

Json? pointToJson(Point? data) => data?.toPostGISJson();
Point? pointFromJson(dynamic data) => data == null
    ? null
    : Point.fromJson(
        data is Json ? data : (data as Map).cast<String, dynamic>(),
      );

class Polygon extends Spatial {
  static const int _minPoints = 3;

  final List<Point> coordinates;

  bool get hasTooFewPoints =>
      coordinates.isNotEmpty && coordinates.length < _minPoints;

  @override
  List<Object?> get props => coordinates;

  const Polygon(this.coordinates);

  factory Polygon.fromJson(Json json) {
    final ring = ((json['coordinates'] as List).first as List)
        .cast<List<dynamic>>()
        .map((p) => Point(p[1] as double, p.first as double))
        .toList();
    while (ring.length > 1 && ring.last == ring.first) {
      ring.removeLast();
    }

    return Polygon(ring);
  }

  Json? asPostGISPolygon() {
    if (coordinates.isEmpty) return null;

    return {
      'type': 'Polygon',
      'coordinates': [
        coordinates.map((p) => [p.longitude, p.latitude]).toList()
          ..add([coordinates.first.longitude, coordinates.first.latitude]),
      ],
    };
  }

  String asWKT() =>
      'POLYGON((${[...coordinates.map((p) => '${p.longitude} ${p.latitude}'), if (coordinates.isNotEmpty) '${coordinates.first.longitude} ${coordinates.first.latitude}'].join(', ')}))';

  @override
  String toString() => coordinates.map((p) => p.toString()).join(', ');
}

Json? polygonToJson(Polygon? data) => data?.asPostGISPolygon();
Polygon? polygonFromJson(dynamic data) => data == null
    ? null
    : Polygon.fromJson(
        data is Json ? data : (data as Map).cast<String, dynamic>(),
      );
