import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';

import 'lazy_field_uses.dart';

class FieldUses extends RecursiveAstVisitor<void> {
  final Element? _field;
  bool inDispose = false;
  bool surelyBefore = false;

  FieldUses(this._field);

  @override
  void visitSimpleIdentifier(SimpleIdentifier node) {
    final element = node.element;
    final isUse =
        element != null &&
        (element == _field ||
            element is PropertyAccessorElement && element.variable == _field);
    if (!isUse) return;

    switch (node.thisOrAncestorOfType<ClassMember>()) {
      case MethodDeclaration(:final name) when name.lexeme == 'dispose':
        inDispose = true;
      case final MethodDeclaration method
          when LazyFieldUses.runBeforeDispose.contains(method.name.lexeme) &&
              _isUnconditional(node, method):
        surelyBefore = true;
      case FieldDeclaration(:final fields)
          when fields.lateKeyword == null ||
              !LazyFieldUses.mayFirstBeReadByDispose(fields) &&
                  _isReadBefore(fields):
        surelyBefore = true;
      case _:
        break;
    }
  }

  bool _isReadBefore(VariableDeclarationList fields) {
    final owner = fields.thisOrAncestorOfType<ClassDeclaration>();

    return fields.variables.every((variable) {
      final element = variable.declaredFragment?.element;
      if (owner == null || element == _field) return false;

      final uses = FieldUses(element);
      owner.accept(uses);

      return uses.surelyBefore;
    });
  }

  bool _isUnconditional(AstNode use, MethodDeclaration method) {
    AstNode child = use;
    AstNode? parent = use.parent;
    while (parent != null && parent != method) {
      final mayBeSkipped = switch (parent) {
        FunctionExpression() ||
        IfStatement() ||
        IfElement() ||
        SwitchStatement() ||
        SwitchExpression() => true,
        ConditionalExpression(:final condition) => condition != child,
        BinaryExpression(:final leftOperand, :final operator) =>
          leftOperand != child &&
              const {'&&', '||', '??'}.contains(operator.lexeme),
        _ => false,
      };
      if (mayBeSkipped) return false;

      child = parent;
      parent = parent.parent;
    }

    return true;
  }
}
