import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';

abstract final class EvaluationOrder {
  static bool isUnconditional(
    AstNode node,
    ConstructorDeclaration constructor,
  ) {
    AstNode child = node;
    AstNode? parent = node.parent;
    while (parent != null && parent != constructor) {
      if (!_passesThrough(parent, child, constructor)) return false;
      child = parent;
      parent = parent.parent;
    }

    return parent == constructor;
  }

  static bool _passesThrough(
    AstNode parent,
    AstNode child,
    ConstructorDeclaration constructor,
  ) => switch (parent) {
    ParenthesizedExpression() ||
    NamedArgument() ||
    ArgumentList() ||
    InstanceCreationExpression() ||
    ConstructorFieldInitializer() ||
    SuperConstructorInvocation() ||
    RedirectingConstructorInvocation() ||
    ExpressionStatement() ||
    ReturnStatement() ||
    BlockFunctionBody() ||
    ExpressionFunctionBody() ||
    AsExpression() ||
    VariableDeclaration() ||
    VariableDeclarationStatement() => true,
    VariableDeclarationList(:final lateKeyword) => lateKeyword == null,
    MethodInvocation(:final target, :final isNullAware) =>
      child == target || !isNullAware,
    PropertyAccess(:final target) => child == target,
    PrefixedIdentifier(:final prefix) => child == prefix,
    CascadeExpression(:final target) => child == target,
    AssignmentExpression(:final rightHandSide, :final operator) =>
      child == rightHandSide && operator.type == TokenType.EQ,
    BinaryExpression(:final leftOperand, :final operator) =>
      child == leftOperand || !operator.type.isShortCircuit,
    Block(:final statements) =>
      parent.parent?.parent == constructor &&
          statements
              .takeWhile((statement) => statement != child)
              .every(
                (statement) =>
                    statement is ExpressionStatement ||
                    statement is VariableDeclarationStatement,
              ),
    _ => false,
  };
}

extension on TokenType {
  bool get isShortCircuit =>
      this == TokenType.AMPERSAND_AMPERSAND ||
      this == TokenType.BAR_BAR ||
      this == TokenType.QUESTION_QUESTION;
}
