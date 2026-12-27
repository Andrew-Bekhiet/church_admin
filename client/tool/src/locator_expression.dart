import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';

class LocatorExpression extends RecursiveAstVisitor<void> {
  static const containerGetterName = 'globalProviderContainer';

  static bool isAccessor(Element? element) =>
      element is GetterElement && element.isStatic && element.name == 'I';

  static bool isContainer(Element? element) =>
      element?.name == containerGetterName &&
      element?.enclosingElement is LibraryElement;

  static bool isBare(SimpleIdentifier node) => switch (node.parent) {
    PrefixedIdentifier(:final identifier) when identifier == node => false,
    PropertyAccess(:final propertyName) when propertyName == node => false,
    MethodInvocation(:final methodName, :final target)
        when methodName == node && target != null =>
      false,
    ConstructorName() => false,
    _ => true,
  };

  static LocatorExpression? tryParse(Expression expression) {
    final parsed = LocatorExpression._(expression);
    expression.accept(parsed);

    return parsed._readsLocator ? parsed : null;
  }

  final Expression expression;
  final Set<Element> requiredElements = {};
  final List<String> problems = [];
  bool _readsLocator = false;

  String get source => expression.toSource();

  LocatorExpression._(this.expression);

  @override
  void visitSimpleIdentifier(SimpleIdentifier node) {
    final element = node.element;
    if (isAccessor(element) || isContainer(element)) _readsLocator = true;
    if (!isBare(node)) return;

    _require(element, node.name);
  }

  @override
  void visitNamedType(NamedType node) {
    if (node.importPrefix != null) {
      problems.add('import prefix in ${node.toSource()}');
    }
    _require(node.element, node.name.lexeme);
    super.visitNamedType(node);
  }

  @override
  void visitMethodInvocation(MethodInvocation node) {
    _requireExtensionOf(node.methodName.element);
    super.visitMethodInvocation(node);
  }

  @override
  void visitPropertyAccess(PropertyAccess node) {
    _requireExtensionOf(node.propertyName.element);
    super.visitPropertyAccess(node);
  }

  @override
  void visitPrefixedIdentifier(PrefixedIdentifier node) {
    _requireExtensionOf(node.identifier.element);
    super.visitPrefixedIdentifier(node);
  }

  void _require(Element? element, String name) {
    switch (element) {
      case null:
        problems.add('unresolved $name');
      case PrefixElement():
        problems.add('import prefix $name');
      case Element(enclosingElement: LibraryElement())
          when !name.startsWith('_'):
        requiredElements.add(element.baseElement);
      case Element(enclosingElement: LibraryElement()):
        problems.add('private $name');
      case _:
        problems.add('$name is not top-level');
    }
  }

  void _requireExtensionOf(Element? member) {
    final extension = member?.enclosingElement;
    if (extension is! ExtensionElement) return;

    final name = extension.name;
    if (name == null || name.startsWith('_')) {
      problems.add('unnamed or private extension for ${member?.name}');
    } else {
      requiredElements.add(extension);
    }
  }
}
