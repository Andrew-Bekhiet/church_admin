import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:church_admin_lints/src/rule_base/house_rule.dart';
import 'package:church_admin_lints/src/rule_base/type_checks.dart';

class PreferBlocTestVisitor extends SimpleAstVisitor<void> {
  static const _testLibraries = [
    'package:test_api/',
    'package:test_core/',
    'package:test/',
    'package:flutter_test/',
  ];

  final HouseRule _rule;

  PreferBlocTestVisitor(this._rule);

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    final type = node.staticType;
    if (!TypeChecks.isOrExtends(type, 'BlocBase')) return;
    if (TypeChecks.isOrExtends(type, 'Mock')) return;
    if (_enclosingTestCallName(node) != 'test') return;

    _rule.reportAtNode(
      node.constructorName,
      arguments: [node.constructorName.type.name.lexeme],
    );
  }

  String? _enclosingTestCallName(AstNode node) {
    for (
      AstNode? ancestor = node.parent;
      ancestor != null;
      ancestor = ancestor.parent
    ) {
      if (ancestor is MethodInvocation && ancestor.target == null) {
        final name = ancestor.methodName.name;
        if (name == 'blocTest') return name;
        if (name == 'test' && _isFromTestPackage(ancestor)) return name;
      }
    }

    return null;
  }

  bool _isFromTestPackage(MethodInvocation invocation) {
    final libraryUri =
        invocation.methodName.element?.library?.uri.toString() ?? '';

    return _testLibraries.any(libraryUri.startsWith);
  }
}
