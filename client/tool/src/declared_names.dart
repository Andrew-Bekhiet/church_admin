import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

class DeclaredNames extends RecursiveAstVisitor<void> {
  final Set<String> names = {};

  @override
  void visitVariableDeclaration(VariableDeclaration node) {
    names.add(node.name.lexeme);
    super.visitVariableDeclaration(node);
  }

  @override
  void visitDeclaredVariablePattern(DeclaredVariablePattern node) {
    names.add(node.name.lexeme);
    super.visitDeclaredVariablePattern(node);
  }

  @override
  void visitFormalParameterList(FormalParameterList node) {
    names.addAll([
      for (final parameter in node.parameters) ?parameter.name?.lexeme,
    ]);
    super.visitFormalParameterList(node);
  }

  @override
  void visitMethodDeclaration(MethodDeclaration node) {
    names.add(node.name.lexeme);
    super.visitMethodDeclaration(node);
  }
}
