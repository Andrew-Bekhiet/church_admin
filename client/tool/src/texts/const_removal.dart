import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';

import 'source_edits.dart';

/// Drops every `const` around an expression that stops being constant.
extension ConstRemoval on SourceEdits {
  void removeConstsAround(AstNode node) {
    for (
      AstNode? parent = node.parent;
      parent != null && parent is! FunctionBody;
      parent = parent.parent
    ) {
      switch (parent) {
        case InstanceCreationExpression(:final keyword?)
            when keyword.lexeme == 'const':
          _remove(keyword);

        case TypedLiteral(:final constKeyword?) ||
            DotShorthandConstructorInvocation(:final constKeyword?):
          _remove(constKeyword);

        case VariableDeclarationList(
              :final FieldDeclaration parent,
              variables: [VariableDeclaration(initializer: StringLiteral())],
              :final keyword?,
            )
            when keyword.lexeme == 'const':
          _turnIntoGetter(parent);

        case VariableDeclarationList(:final keyword?)
            when keyword.lexeme == 'const':
          replace(keyword.offset, keyword.end, 'final');
      }
    }
  }

  void _remove(Token keyword) => replace(
    keyword.offset,
    keyword.next?.offset ?? keyword.end,
    '',
  );

  void _turnIntoGetter(FieldDeclaration field) {
    final variable = field.fields.variables.single;
    if (variable.equals case final equals?) {
      replace(
        field.fields.offset,
        equals.end,
        'String get ${variable.name.lexeme} =>',
      );
    }
  }
}
