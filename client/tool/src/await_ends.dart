import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

/// Where each await of one function body ends, those of nested functions left
/// out.
class AwaitEnds extends RecursiveAstVisitor<void> {
  final FunctionBody _body;
  final List<int> ends = [];

  AwaitEnds(this._body);

  @override
  void visitAwaitExpression(AwaitExpression node) {
    if (node.thisOrAncestorOfType<FunctionBody>() == _body) ends.add(node.end);
    super.visitAwaitExpression(node);
  }
}
