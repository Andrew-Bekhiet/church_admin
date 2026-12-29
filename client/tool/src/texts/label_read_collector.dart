import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';

import 'label_read.dart';

class LabelReadCollector extends GeneralizingAstVisitor<void> {
  static EnumField? _enumFieldOf(Element? element) =>
      switch (element?.baseElement.enclosingElement) {
        final EnumElement declaration => (
          enumName: declaration.displayName,
          field: element?.displayName ?? '',
        ),
        _ => null,
      };

  final List<LabelRead> found = [];

  @override
  void visitPropertyAccess(PropertyAccess node) {
    final field = _enumFieldOf(node.propertyName.element);
    if (field != null) {
      final isPlain = node.operator.lexeme == '.';
      found.add(
        LabelRead(
          field,
          node: isPlain ? node : null,
          target: isPlain ? node.target : null,
        ),
      );
    }
    node.target?.accept(this);
  }

  @override
  void visitPrefixedIdentifier(PrefixedIdentifier node) {
    if (_enumFieldOf(node.identifier.element) case final field?) {
      found.add(LabelRead(field, node: node, target: node.prefix));
    }
  }

  @override
  void visitSimpleIdentifier(SimpleIdentifier node) {
    if (_enumFieldOf(node.element) case final field?) {
      found.add(LabelRead(field));
    }
  }

  @override
  void visitPatternField(PatternField node) {
    if (_enumFieldOf(node.element) case final field?) {
      found.add(LabelRead(field));
    }
    super.visitPatternField(node);
  }
}
