import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:church_admin_lints/src/rule_base/house_rule.dart';

class AvoidFindersByContentVisitor extends SimpleAstVisitor<void> {
  final HouseRule _rule;
  final Set<String> _finders;

  AvoidFindersByContentVisitor(this._rule, {required this._finders});

  @override
  void visitMethodInvocation(MethodInvocation node) {
    final name = node.methodName.name;
    final isCommonFinder =
        node.methodName.element?.enclosingElement?.name == 'CommonFinders';
    if (isCommonFinder && _finders.contains(name)) {
      _rule.reportAtNode(node, arguments: [name]);
    }
  }
}
