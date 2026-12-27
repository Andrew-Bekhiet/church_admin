import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';

class ReferenceCollector extends GeneralizingAstVisitor<void> {
  static String? keyOf(Element? element) {
    final base = element?.baseElement;
    final enclosing = base?.enclosingElement;
    if (enclosing is ExtensionElement) return keyOf(enclosing);
    if (base == null || enclosing is! LibraryElement) return null;

    return '${enclosing.uri}#${base.name?.replaceAll('=', '')}';
  }

  final String _libraryUri;
  final Set<({String? prefix, String key, bool implicit})> references = {};

  ReferenceCollector(this._libraryUri);

  @override
  void visitNode(AstNode node) {
    if (node is Directive) return;

    switch (node) {
      case SimpleIdentifier(:final element):
        _add(_prefixOf(node), element);
      case NamedType(:final importPrefix, :final Element? element) ||
          ExtensionOverride(:final importPrefix, :final Element? element):
        _add(importPrefix?.name.lexeme, element);
      case MethodReferenceExpression(:final element):
        _add(null, element);
      case PatternField(:final element):
        _add(null, element);
      case RelationalPattern(:final element):
        _add(null, element);
    }
    if (node case CompoundAssignmentExpression(
      :final readElement,
      :final writeElement,
    )) {
      _add(null, readElement);
      _add(null, writeElement);
    }
    super.visitNode(node);
  }

  void _add(String? prefix, Element? element) {
    final key = keyOf(element);
    if (key == null || key.startsWith('$_libraryUri#')) return;

    final isExtensionMember =
        element?.baseElement.enclosingElement is ExtensionElement;
    references.add((prefix: prefix, key: key, implicit: isExtensionMember));
  }

  String? _prefixOf(SimpleIdentifier name) {
    final qualifier = switch (name.parent) {
      PrefixedIdentifier(:final prefix, :final identifier)
          when identifier == name =>
        prefix,
      MethodInvocation(:final target, :final methodName)
          when methodName == name =>
        target,
      PropertyAccess(:final target, :final propertyName)
          when propertyName == name =>
        target,
      _ => null,
    };

    return qualifier is SimpleIdentifier && qualifier.element is PrefixElement
        ? qualifier.name
        : null;
  }
}
