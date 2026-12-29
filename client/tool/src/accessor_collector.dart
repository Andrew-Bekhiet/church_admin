import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

import 'locator_accessors.dart';

class AccessorCollector extends RecursiveAstVisitor<void> {
  final Map<String, String> _refExpressions;
  final Set<String> _except;

  AccessorCollector(this._refExpressions, this._except);

  @override
  void visitMethodDeclaration(MethodDeclaration node) {
    final className = node.declaredFragment?.element.enclosingElement?.name;
    if (className == null ||
        _except.contains(className) ||
        !node.isGetter ||
        !node.isStatic ||
        node.name.lexeme != LocatorAccessors.accessorName) {
      return;
    }

    if (node.body case ExpressionFunctionBody(:final expression)) {
      _refExpressions[className] = expression
          .toSource()
          .replaceFirst(LocatorAccessors.containerName, 'ref')
          .replaceFirst('(provider)', '($className.provider)');
    }
  }
}
