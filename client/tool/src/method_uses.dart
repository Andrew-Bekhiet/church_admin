import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

class MethodUses extends RecursiveAstVisitor<void> {
  final MethodDeclaration _method;
  final List<MethodInvocation> invocations = [];
  final List<SimpleIdentifier> tearOffs = [];

  MethodUses(this._method);

  @override
  void visitSimpleIdentifier(SimpleIdentifier node) {
    if (node.element?.baseElement != _method.declaredFragment?.element) return;

    if (node.parent case final MethodInvocation invocation
        when invocation.methodName == node) {
      invocations.add(invocation);
    } else {
      tearOffs.add(node);
    }
  }
}
