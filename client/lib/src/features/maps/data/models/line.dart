part of 'spatial.dart';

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
