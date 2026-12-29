import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:church_admin_lints/src/rule_base/house_rule.dart';

class PreferStadiumBorderVisitor extends SimpleAstVisitor<void> {
  static const _circularConstructors = {'BorderRadius', 'Radius'};

  final HouseRule _rule;
  final num _minimumRadius;

  PreferStadiumBorderVisitor(this._rule, {required this._minimumRadius});

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    final constructor = node.constructorName;
    final isCircular =
        constructor.name?.name == 'circular' &&
        _circularConstructors.contains(constructor.type.name.lexeme);
    if (!isCircular) return;

    final radius = switch (node.argumentList.arguments.firstOrNull) {
      IntegerLiteral(:final value?) => value,
      DoubleLiteral(:final value) => value,
      _ => null,
    };
    if (radius != null && radius >= _minimumRadius) {
      _rule.reportAtNode(node, arguments: [radius.toString()]);
    }
  }
}
