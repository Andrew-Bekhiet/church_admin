import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:church_admin_lints/src/rule_base/house_rule.dart';

class DocCommentOnPrivateMemberVisitor extends SimpleAstVisitor<void> {
  final HouseRule _rule;

  DocCommentOnPrivateMemberVisitor(this._rule);

  @override
  void visitComment(Comment node) {
    final names = _declaredNamesOf(node.parent);
    final isPrivate =
        names.isNotEmpty && names.every((name) => name.startsWith('_'));
    if (isPrivate) _rule.reportAtNode(node);
  }

  List<String> _declaredNamesOf(AstNode? declaration) => switch (declaration) {
    FieldDeclaration(:final fields) ||
    TopLevelVariableDeclaration(variables: final fields) => [
      for (final variable in fields.variables) variable.name.lexeme,
    ],
    ConstructorDeclaration(:final name?) => [name.lexeme],
    ClassDeclaration(:final namePart) ||
    EnumDeclaration(:final namePart) ||
    ExtensionTypeDeclaration(:final namePart) => [namePart.typeName.lexeme],
    MethodDeclaration(:final name) ||
    FunctionDeclaration(:final name) ||
    MixinDeclaration(:final name) ||
    TypeAlias(:final name) => [name.lexeme],
    ExtensionDeclaration(:final name?) => [name.lexeme],
    _ => const [],
  };
}
