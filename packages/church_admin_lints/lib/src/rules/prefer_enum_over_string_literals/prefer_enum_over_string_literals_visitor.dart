import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:church_admin_lints/src/rule_base/house_rule.dart';

class PreferEnumOverStringLiteralsVisitor extends SimpleAstVisitor<void> {
  static const _wireBoundaryMethodNames = {'fromJson', 'toJson', 'readValue'};
  static const _minimumLiteralMapKeys = 3;

  final HouseRule _rule;

  PreferEnumOverStringLiteralsVisitor(this._rule);

  @override
  void visitConstantPattern(ConstantPattern node) {
    final matchedType = node.matchedValueType;
    final isStringLiteralPattern =
        _isNonEmptyStringLiteral(node.expression) &&
        matchedType != null &&
        matchedType.isDartCoreString;
    if (!isStringLiteralPattern || _isInsideWireBoundaryMethod(node)) return;

    final scrutinee = _scrutineeOf(node);
    final isExternalScrutinee =
        scrutinee != null && _readsExternalMember(scrutinee);
    if (isExternalScrutinee || _isExternalPatternField(node)) return;

    _rule.reportAtNode(node);
  }

  @override
  void visitBinaryExpression(BinaryExpression node) {
    final isEquality =
        node.operator.type == TokenType.EQ_EQ ||
        node.operator.type == TokenType.BANG_EQ;
    if (!isEquality) return;

    final left = node.leftOperand;
    final right = node.rightOperand;
    final compared = _isNonEmptyStringLiteral(right)
        ? left
        : _isNonEmptyStringLiteral(left)
        ? right
        : null;
    final comparedType = compared?.staticType;
    if (compared == null ||
        comparedType == null ||
        !comparedType.isDartCoreString) {
      return;
    }
    if (_isInsideWireBoundaryMethod(node) || _readsExternalMember(compared)) {
      return;
    }

    _rule.reportAtNode(node);
  }

  @override
  void visitSetOrMapLiteral(SetOrMapLiteral node) {
    if (!node.isMap || !_hasStringKeysAndTypedValues(node.staticType)) return;
    if (_isPassedToExternalMember(node) || _isNestedInJsonShapedMap(node)) {
      return;
    }

    final literalKeyCount = node.elements
        .whereType<MapLiteralEntry>()
        .where((entry) => _isNonEmptyStringLiteral(entry.key))
        .length;
    if (literalKeyCount < _minimumLiteralMapKeys ||
        _isInsideWireBoundaryMethod(node)) {
      return;
    }

    _rule.reportAtToken(node.leftBracket);
  }

  bool _hasStringKeysAndTypedValues(DartType? type) => switch (type) {
    InterfaceType(typeArguments: [final key, final value]) =>
      key.isDartCoreString && !_isUntyped(value),
    _ => false,
  };

  bool _isJsonShapedMap(DartType? type) => switch (type) {
    InterfaceType(typeArguments: [final key, final value]) =>
      key.isDartCoreString && _isUntyped(value),
    _ => false,
  };

  bool _isUntyped(DartType type) =>
      type is DynamicType || type.isDartCoreObject;

  bool _isPassedToExternalMember(SetOrMapLiteral node) {
    final argument = node.parent is NamedArgument ? node.parent : node;
    final arguments = argument?.parent;
    if (arguments is! ArgumentList) return false;

    return switch (arguments.parent) {
      MethodInvocation(:final methodName) => _isDeclaredOutsidePackage(
        node,
        methodName.element,
      ),
      InstanceCreationExpression(:final constructorName) =>
        _isDeclaredOutsidePackage(node, constructorName.element),
      _ => false,
    };
  }

  bool _isNestedInJsonShapedMap(SetOrMapLiteral node) =>
      node.parent?.thisOrAncestorMatching(
        (ancestor) =>
            ancestor is SetOrMapLiteral &&
            ancestor.isMap &&
            _isJsonShapedMap(ancestor.staticType),
      ) !=
      null;

  bool _isNonEmptyStringLiteral(Expression expression) =>
      expression is StringLiteral &&
      (expression.stringValue?.isNotEmpty ?? false);

  bool _isInsideWireBoundaryMethod(AstNode node) =>
      node.thisOrAncestorMatching(
        (ancestor) => switch (ancestor) {
          MethodDeclaration(:final name) || FunctionDeclaration(:final name) =>
            _wireBoundaryMethodNames.contains(name.lexeme),
          ConstructorDeclaration(:final name, :final factoryKeyword) =>
            factoryKeyword != null &&
                _wireBoundaryMethodNames.contains(name?.lexeme),
          _ => false,
        },
      ) !=
      null;

  bool _isExternalPatternField(ConstantPattern pattern) =>
      pattern.thisOrAncestorMatching(
        (ancestor) =>
            ancestor is PatternField &&
            _isDeclaredOutsidePackage(ancestor, ancestor.element),
      ) !=
      null;

  Expression? _scrutineeOf(ConstantPattern pattern) {
    for (AstNode? node = pattern.parent; node != null; node = node.parent) {
      switch (node) {
        case SwitchStatement(:final expression) ||
            SwitchExpression(:final expression) ||
            IfStatement(:final expression) ||
            IfElement(:final expression):
          return expression;
        case PatternAssignment(:final expression) ||
            PatternVariableDeclaration(:final expression):
          return expression;
      }
    }

    return null;
  }

  bool _readsExternalMember(Expression expression) => switch (expression) {
    ParenthesizedExpression(:final expression) => _readsExternalMember(
      expression,
    ),
    RecordLiteral(:final fields) => fields.any(
      (field) => _readsExternalMember(field.fieldExpression),
    ),
    PrefixedIdentifier(:final identifier) => _isDeclaredOutsidePackage(
      expression,
      identifier.element,
    ),
    PropertyAccess(:final propertyName) => _isDeclaredOutsidePackage(
      expression,
      propertyName.element,
    ),
    MethodInvocation(:final methodName) => _isDeclaredOutsidePackage(
      expression,
      methodName.element,
    ),
    SimpleIdentifier(:final element) => _isDeclaredOutsidePackage(
      expression,
      element,
    ),
    _ => false,
  };

  bool _isDeclaredOutsidePackage(AstNode use, Element? member) {
    final memberUri = member?.library?.uri;
    final unit = use.root;
    final useUri = unit is CompilationUnit
        ? unit.declaredFragment?.element.uri
        : null;
    if (memberUri == null || useUri == null) return false;

    return _packageOf(memberUri) != _packageOf(useUri);
  }

  String _packageOf(Uri uri) => uri.scheme == 'package'
      ? 'package:${uri.pathSegments.first}'
      : uri.scheme;
}
