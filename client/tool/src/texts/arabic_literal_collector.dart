import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

import 'arabic_literal.dart';

class ArabicLiteralCollector extends RecursiveAstVisitor<void> {
  final List<ArabicLiteral> found = [];

  @override
  void visitAdjacentStrings(AdjacentStrings node) {
    _add(node);
    for (final string in node.strings) {
      if (string is StringInterpolation) string.visitChildren(this);
    }
  }

  @override
  void visitSimpleStringLiteral(SimpleStringLiteral node) => _add(node);

  @override
  void visitStringInterpolation(StringInterpolation node) {
    _add(node);
    node.visitChildren(this);
  }

  void _add(StringLiteral node) {
    final literal = ArabicLiteral(node);
    if (ArabicLiteral.arabicScript.hasMatch(literal.template)) {
      found.add(literal);
    }
  }
}
