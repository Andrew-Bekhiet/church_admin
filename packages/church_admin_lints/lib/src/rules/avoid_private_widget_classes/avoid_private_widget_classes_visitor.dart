import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:church_admin_lints/src/rule_base/house_rule.dart';
import 'package:church_admin_lints/src/rule_base/type_checks.dart';

class AvoidPrivateWidgetClassesVisitor extends SimpleAstVisitor<void> {
  final HouseRule _rule;

  AvoidPrivateWidgetClassesVisitor(this._rule);

  @override
  void visitClassDeclaration(ClassDeclaration node) {
    final name = node.namePart.typeName.lexeme;
    final isWidget = TypeChecks.isElementOrExtends(
      node.declaredFragment?.element,
      'Widget',
    );
    if (name.startsWith('_') && isWidget) {
      _rule.reportAtNode(node.namePart, arguments: [name]);
    }
  }
}
