part of 'spatial.dart';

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
