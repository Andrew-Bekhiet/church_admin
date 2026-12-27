import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

class TestAppCollector extends RecursiveAstVisitor<void> {
  static const providerName = 'TranslationProvider';
  static final anyName = RegExp(
    r'\b(MaterialApp|ChurchAdminApp|ChurchAdminSplashScreen)\b',
  );

  final List<InstanceCreationExpression> withoutTexts = [];

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    final name = node.constructorName.type.name.lexeme;
    if (name == providerName) return;
    if (anyName.stringMatch(name) != name) {
      super.visitInstanceCreationExpression(node);

      return;
    }

    withoutTexts.add(node);
  }
}
