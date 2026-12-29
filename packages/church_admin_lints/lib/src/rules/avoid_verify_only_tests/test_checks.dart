import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/type.dart';

/// What a test body checks: outcomes, or calls on mocks.
class TestChecks extends RecursiveAstVisitor<void> {
  static const _mockLibraries = ['package:mocktail/', 'package:mockito/'];
  static final _verification = RegExp('^verify');
  static final _expectation = RegExp('^_?(expect|check|fail)');
  static const _expectingArguments = {'expect', 'errors'};

  final List<DartType?> verifiedTypes = [];
  bool hasExpectation = false;

  @override
  void visitNamedArgument(NamedArgument node) {
    if (_expectingArguments.contains(node.name.lexeme)) hasExpectation = true;
    super.visitNamedArgument(node);
  }

  @override
  void visitMethodInvocation(MethodInvocation node) {
    if (_expectation.hasMatch(node.methodName.name)) hasExpectation = true;
    super.visitMethodInvocation(node);
  }

  @override
  void visitFunctionExpressionInvocation(FunctionExpressionInvocation node) {
    if (_isMockVerification(node.function)) {
      verifiedTypes.addAll(node.argumentList.arguments.map(_targetTypeOf));
    }
    super.visitFunctionExpressionInvocation(node);
  }

  bool _isMockVerification(Expression function) {
    if (function is! SimpleIdentifier) return false;
    if (!_verification.hasMatch(function.name)) return false;
    final library = function.element?.library?.uri.toString() ?? '';

    return _mockLibraries.any(library.startsWith);
  }

  DartType? _targetTypeOf(Argument argument) {
    final verified = switch (argument.argumentExpression) {
      FunctionExpression(body: ExpressionFunctionBody(:final expression)) =>
        expression,
      final other => other,
    };

    return switch (verified) {
      MethodInvocation(:final realTarget) => realTarget?.staticType,
      PropertyAccess(:final realTarget) => realTarget.staticType,
      PrefixedIdentifier(:final prefix) => prefix.staticType,
      _ => null,
    };
  }
}
