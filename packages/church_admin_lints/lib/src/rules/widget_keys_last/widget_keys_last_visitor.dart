import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:church_admin_lints/src/rule_base/house_rule.dart';

class WidgetKeysLastVisitor extends SimpleAstVisitor<void> {
  static bool _holdsWidgetKeys(CompilationUnitMember declaration) =>
      declaration is ClassDeclaration &&
      declaration.extendsClause?.superclass.name.lexeme == 'WidgetKeys';

  final HouseRule _rule;

  WidgetKeysLastVisitor(this._rule);

  @override
  void visitCompilationUnit(CompilationUnit node) {
    final lastOther = node.declarations.lastIndexWhere(
      (declaration) => !_holdsWidgetKeys(declaration),
    );
    for (final early in node.declarations.take(lastOther + 1)) {
      if (early is! ClassDeclaration || !_holdsWidgetKeys(early)) continue;

      final name = early.namePart.typeName;
      _rule.reportAtOffset(
        name.offset,
        name.length,
        arguments: [name.lexeme],
      );
    }
  }
}
