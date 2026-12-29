import 'package:church_admin/src/features/maps/data/models/spatial.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const first = Point(30.1, 31.2);
  const second = Point(30.1, 31.3);
  const third = Point(30.2, 31.3);
  const fourth = Point(30.2, 31.2);

  test('a boundary is stored as a ring that ends where it starts', () {
    const drawn = Polygon([first, second, third]);

    expect(drawn.asPostGISPolygon(), {
      'type': 'Polygon',
      'coordinates': [
        [
          [31.2, 30.1],
          [31.3, 30.1],
          [31.3, 30.2],
          [31.2, 30.1],
        ],
      ],
    });
  });

  test('a boundary keeps its points however often it is saved and loaded', () {
    const drawn = Polygon([first, second, third]);

    final loadedOnce = polygonFromJson(polygonToJson(drawn));
    final loadedTwice = polygonFromJson(polygonToJson(loadedOnce));

    expect(loadedTwice, drawn);
  });

  test('a boundary stored with repeated closing points loads without them', () {
    const stored = Polygon([
      first,
      second,
      third,
      first,
      first,
    ]);

    expect(
      polygonFromJson(polygonToJson(stored)),
      const Polygon([first, second, third]),
    );
  });

  test('a boundary that passes through its first point again keeps it', () {
    const drawn = Polygon([first, second, first, third, fourth]);

    expect(polygonFromJson(polygonToJson(drawn)), drawn);
  });

  test('a boundary of only one point loads as it was drawn', () {
    const drawn = Polygon([first]);

    expect(polygonFromJson(polygonToJson(drawn)), drawn);
  });
}
