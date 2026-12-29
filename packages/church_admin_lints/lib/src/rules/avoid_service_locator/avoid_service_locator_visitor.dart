import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:church_admin_lints/src/config/rule_options.dart';
import 'package:church_admin_lints/src/rule_base/house_rule.dart';
import 'package:church_admin_lints/src/rules/avoid_service_locator/shared_accessors.dart';

class AvoidServiceLocatorVisitor extends SimpleAstVisitor<void> {
  static const _locatorGetterName = 'I';
  static const _containerName = 'globalProviderContainer';
  static const _scopeName = 'ProviderScope';
  static const _scopeLookupName = 'containerOf';

  final HouseRule _rule;
  final RuleOptions _options;
  final SharedAccessors _sharedAccessors;

  AvoidServiceLocatorVisitor(this._rule, this._options, this._sharedAccessors);

  @override
  void visitSimpleIdentifier(SimpleIdentifier node) {
    if (node.parent is Label || node.parent is Combinator) return;

    if (_classOfLocatorGetter(node) case final className?) {
      if (!_mayReadSharedAccessor(node, className)) {
        _reportUnlessAllowed(_qualifiedAccessOf(node));
      }
    } else if (node.name == _containerName) {
      if (!_isInsideSharedAccessor(node)) _reportUnlessAllowed(node);
    } else if (_scopeOfContainerLookup(node) case final scope?) {
      _report(node, from: scope);
    }
  }

  bool _mayReadSharedAccessor(SimpleIdentifier node, String className) {
    final filePath = _filePathOf(node);

    return filePath != null &&
        _sharedAccessors.belongTo(className) &&
        _sharedAccessors.mayBeReadIn(_options.relativePathOf(filePath));
  }

  void _reportUnlessAllowed(AstNode access) {
    final filePath = _filePathOf(access);
    if (filePath == null || _options.covers(filePath)) {
      _report(access, from: access);
    }
  }

  void _report(AstNode access, {required AstNode from}) => _rule.reportAtOffset(
    from.offset,
    access.end - from.offset,
    arguments: [
      if (from == access)
        access.toSource()
      else
        '${from.toSource()}.${access.toSource()}',
    ],
  );

  String? _classOfLocatorGetter(SimpleIdentifier node) =>
      switch (node.element) {
        PropertyAccessorElement(
          isStatic: true,
          enclosingElement: InterfaceElement(:final name?),
        )
            when node.name == _locatorGetterName =>
          name,
        _ => null,
      };

  bool _isInsideSharedAccessor(AstNode node) {
    final method = node.thisOrAncestorOfType<MethodDeclaration>();

    return method != null &&
        method.isGetter &&
        method.isStatic &&
        method.name.lexeme == _locatorGetterName &&
        _sharedAccessors.belongTo(
          method.declaredFragment?.element.enclosingElement?.name,
        );
  }

  Expression? _scopeOfContainerLookup(SimpleIdentifier node) =>
      switch ((node.parent, node.element)) {
        (
          MethodInvocation(:final methodName, :final target?),
          MethodElement(isStatic: true, :final enclosingElement?),
        )
            when methodName == node &&
                node.name == _scopeLookupName &&
                enclosingElement.name == _scopeName =>
          target,
        _ => null,
      };

  AstNode _qualifiedAccessOf(SimpleIdentifier node) => switch (node.parent) {
    final PrefixedIdentifier prefixed when prefixed.identifier == node =>
      prefixed,
    final PropertyAccess access when access.propertyName == node => access,
    _ => node,
  };

  String? _filePathOf(AstNode node) => switch (node.root) {
    CompilationUnit(:final declaredFragment?) =>
      declaredFragment.source.fullName,
    _ => null,
  };
}
