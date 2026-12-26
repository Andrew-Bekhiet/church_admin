part of 'spatial.dart';

class Polygon extends Spatial {
  static List<Point> _withoutClosingPoints(List<Point> ring) => switch (ring) {
    [final first, ...final rest] => [
      first,
      ...rest.take(rest.lastIndexWhere((point) => point != first) + 1),
    ],
    [] => ring,
  };

  final List<Point> coordinates;

  @override
  List<Object?> get props => coordinates;

  const Polygon(this.coordinates);

  Polygon.fromJson(Json json)
    : this(
        _withoutClosingPoints([
          for (final p in (json['coordinates'] as List).firstOrNull ?? const [])
            Point(p[1], p[0]),
        ]),
      );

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
    : Polygon.fromJson(data is Json ? data : data.cast<String, dynamic>());
