import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:church_admin_lints/src/rule_base/house_rule.dart';

class DisposeReturnsVoidVisitor extends SimpleAstVisitor<void> {
  final HouseRule _rule;

  DisposeReturnsVoidVisitor(this._rule);

  @override
  void visitMethodDeclaration(MethodDeclaration node) {
    if (node.name.lexeme != 'dispose' || node.isStatic) return;
    final method = node.declaredFragment?.element;
    if (method == null) return;
    final defersTeardown =
        node.body.isAsynchronous || _returnsFuture(method.returnType);
    if (!defersTeardown || !_overridesVoidDispose(method)) return;

    _rule.reportAtToken(node.name);
  }

  bool _returnsFuture(DartType type) =>
      type.isDartAsyncFuture || type.isDartAsyncFutureOr;

  bool _overridesVoidDispose(ExecutableElement method) {
    final owner = method.enclosingElement;
    if (owner is! InterfaceElement) return false;

    return owner.allSupertypes.any((supertype) {
      final inherited = supertype.element.getMethod('dispose');

      return inherited != null && inherited.returnType is VoidType;
    });
  }
}
