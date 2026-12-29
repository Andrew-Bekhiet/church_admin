import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:church_admin_lints/src/rule_base/house_rule.dart';

class DisposeLastVisitor extends SimpleAstVisitor<void> {
  final HouseRule _rule;

  DisposeLastVisitor(this._rule);

  @override
  void visitClassDeclaration(ClassDeclaration node) {
    final members = node.body.members;
    for (final member in members) {
      if (member is MethodDeclaration &&
          !member.isStatic &&
          member.name.lexeme == 'dispose' &&
          member != members.last) {
        _rule.reportAtToken(member.name);
      }
    }
  }
}
