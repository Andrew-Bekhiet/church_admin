import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:church_admin_lints/src/rule_base/house_rule.dart';

class AvoidAssignmentInArgumentVisitor extends SimpleAstVisitor<void> {
  final HouseRule _rule;

  AvoidAssignmentInArgumentVisitor(this._rule);

  @override
  void visitAssignmentExpression(AssignmentExpression node) {
    AstNode? parent = node.parent;
    while (parent is ParenthesizedExpression) {
      parent = parent.parent;
    }
    final isArgument =
        parent is ArgumentList ||
        parent is NamedArgument && parent.parent is ArgumentList;
    if (isArgument) _rule.reportAtNode(node);
  }
}
