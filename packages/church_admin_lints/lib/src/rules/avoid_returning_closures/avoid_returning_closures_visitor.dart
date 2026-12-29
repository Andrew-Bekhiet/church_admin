import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:church_admin_lints/src/rule_base/house_rule.dart';

class AvoidReturningClosuresVisitor extends SimpleAstVisitor<void> {
  static AstNode _outermostValueOf(Expression closure) {
    AstNode value = closure;
    for (
      AstNode? parent = value.parent;
      parent != null && _passesOn(parent, value);
      parent = value.parent
    ) {
      value = parent;
    }

    return value;
  }

  static bool _passesOn(AstNode parent, AstNode value) => switch (parent) {
    ParenthesizedExpression() ||
    SwitchExpressionCase() ||
    SwitchExpression() => true,
    ConditionalExpression(:final condition) => condition != value,
    BinaryExpression(:final operator) => operator.lexeme == '??',
    _ => false,
  };

  static String _nameOf(FunctionBody body) => switch (body.parent) {
    MethodDeclaration(:final name) => "'${name.lexeme}'",
    FunctionExpression(parent: FunctionDeclaration(:final name)) =>
      "'${name.lexeme}'",
    _ => 'A closure',
  };

  final HouseRule _rule;

  AvoidReturningClosuresVisitor(this._rule);

  @override
  void visitFunctionExpression(FunctionExpression node) {
    if (node.parent is FunctionDeclaration) return;

    final returningBody = switch (_outermostValueOf(node).parent) {
      final ExpressionFunctionBody body => body,
      final ReturnStatement statement =>
        statement.thisOrAncestorOfType<FunctionBody>(),
      _ => null,
    };
    if (returningBody == null) return;

    _rule.reportAtOffset(
      node.offset,
      node.parameters?.length ?? node.length,
      arguments: [_nameOf(returningBody)],
    );
  }
}
