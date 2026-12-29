import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:church_admin_lints/src/rule_base/house_rule.dart';

class AvoidNestedCascadeVisitor extends SimpleAstVisitor<void> {
  final HouseRule _rule;

  AvoidNestedCascadeVisitor(this._rule);

  @override
  void visitCascadeExpression(CascadeExpression node) {
    if (_isNestedInLargerExpression(node)) _rule.reportAtNode(node);
  }

  bool _isNestedInLargerExpression(CascadeExpression cascade) {
    AstNode child = cascade;
    for (AstNode? node = cascade.parent; node != null; node = node.parent) {
      if (_endsTheValue(node)) return false;
      if (_wrapsChildInLargerExpression(node, child)) return true;
      child = node;
    }

    return false;
  }

  bool _endsTheValue(AstNode node) =>
      node is Statement ||
      node is VariableDeclaration ||
      node is FunctionBody ||
      node is ConstructorFieldInitializer ||
      node is CollectionElement && node is! Expression;

  bool _wrapsChildInLargerExpression(AstNode node, AstNode child) =>
      switch (node) {
        ConditionalExpression() ||
        BinaryExpression() ||
        ParenthesizedExpression() ||
        AsExpression() ||
        IsExpression() ||
        PrefixExpression() ||
        PostfixExpression() => true,
        MethodInvocation(:final target) ||
        PropertyAccess(:final target) ||
        IndexExpression(:final target) => target == child,
        _ => false,
      };
}
