import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:church_admin_lints/src/rule_base/house_rule.dart';

class AvoidDateTimeNowInTestsVisitor extends SimpleAstVisitor<void> {
  final HouseRule _rule;

  AvoidDateTimeNowInTestsVisitor(this._rule);

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    final constructor = node.constructorName;
    final isDateTimeNow =
        constructor.type.name.lexeme == 'DateTime' &&
        constructor.name?.name == 'now';
    if (isDateTimeNow) _rule.reportAtNode(node);
  }
}
