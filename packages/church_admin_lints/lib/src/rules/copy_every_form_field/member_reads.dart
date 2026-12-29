import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';

/// The fields of a class, inherited ones too, that some of its methods read,
/// directly or through its other methods and getters.
class MemberReads extends RecursiveAstVisitor<void> {
  static FieldElement? fieldReadBy(SimpleIdentifier node) {
    final variable = switch (node.element) {
      GetterElement(:final variable) => variable,
      final other => other,
    };
    if (variable is! FieldElement || !variable.isOriginDeclaration) return null;

    return variable.baseElement;
  }

  final Set<InstanceElement> _ownTypes;
  final Map<Element?, MethodDeclaration> _methodsByElement;
  final Set<MethodDeclaration> _followed = {};
  final Map<FieldElement, AstNode> placeByField = {};

  MemberReads(InterfaceElement type, List<MethodDeclaration> methods)
    : _ownTypes = {
        type,
        for (final supertype in type.allSupertypes) supertype.element,
      },
      _methodsByElement = {
        for (final method in methods) method.declaredFragment?.element: method,
      };

  void follow(MethodDeclaration method) {
    if (_followed.add(method)) method.body.accept(this);
  }

  @override
  void visitSimpleIdentifier(SimpleIdentifier node) {
    final field = fieldReadBy(node);
    if (field != null && _ownTypes.contains(field.enclosingElement)) {
      placeByField.putIfAbsent(field, () => node);
    }
    if (_methodsByElement[node.element] case final method?) follow(method);
  }
}
