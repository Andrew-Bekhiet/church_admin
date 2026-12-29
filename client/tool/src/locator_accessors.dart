import 'package:analyzer/dart/analysis/results.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/element/element.dart';

import 'accessor_collector.dart';

/// What each static `I` getter reads from the global container, as the
/// expression a widget writes in its place.
class LocatorAccessors {
  static const containerName = 'globalProviderContainer';
  static const accessorName = 'I';

  final Map<String, String> _refExpressions = {};

  LocatorAccessors(
    Iterable<ResolvedUnitResult> units, {
    required Set<String> except,
  }) {
    final collector = AccessorCollector(_refExpressions, except);
    for (final unit in units) {
      unit.unit.accept(collector);
    }
  }

  String? refExpressionFor(SimpleIdentifier node) => switch (node.element) {
    GetterElement(
      isStatic: true,
      enclosingElement: InterfaceElement(:final name?),
    )
        when node.name == accessorName =>
      _refExpressions[name],
    _ => null,
  };

  bool isContainer(SimpleIdentifier node) =>
      node.name == containerName &&
      node.element?.enclosingElement is LibraryElement;
}
