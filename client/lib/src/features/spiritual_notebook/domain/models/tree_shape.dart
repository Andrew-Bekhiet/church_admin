import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:collection/collection.dart';

/// The shape the Core gives a tree at its stage.
enum TreeShape {
  seed('seed'),
  sprout('sprout'),
  seedling('seedling'),
  youngTree('young_tree'),
  leafyTree('leafy_tree'),
  bigTree('big_tree'),
  fruitingTree('fruiting_tree'),
  perennialTree('perennial_tree');

  static TreeShape? maybeFromWire(String? wireName) =>
      values.firstWhereOrNull((known) => known.wireName == wireName);

  final String wireName;

  String get label => t.notebook.treeShape(shape: this);

  bool get bearsFruit => this == fruitingTree || this == perennialTree;

  const TreeShape(this.wireName);
}
