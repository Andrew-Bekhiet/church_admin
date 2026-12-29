import 'package:collection/collection.dart';

/// The shape the Core gives a tree at its stage.
enum TreeShape {
  seed('seed', 'بذرة'),
  sprout('sprout', 'برعم'),
  seedling('seedling', 'شتلة'),
  youngTree('young_tree', 'شجرة صغيرة'),
  leafyTree('leafy_tree', 'شجرة مورقة'),
  bigTree('big_tree', 'شجرة كبيرة'),
  fruitingTree('fruiting_tree', 'شجرة مثمرة'),
  perennialTree('perennial_tree', 'شجرة معمّرة');

  static TreeShape? maybeFromWire(String? wireName) =>
      values.firstWhereOrNull((known) => known.wireName == wireName);

  final String wireName;
  final String label;

  bool get bearsFruit => this == fruitingTree || this == perennialTree;

  const TreeShape(this.wireName, this.label);
}
