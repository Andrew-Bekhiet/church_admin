import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

import 'provider_uses_collector.dart';

/// Finds the providers that a library declares, and what each one uses.
class ProviderCollector extends RecursiveAstVisitor<void> {
  static final anyProviderOrRef = RegExp(r'Provider\b|\bRef\b');
  static const _readableKinds = {
    'Provider',
    'FutureProvider',
    'StreamProvider',
  };

  final Map<String, List<NamedProviderUse>> usesByProvider = {};

  /// Providers whose ref is used by other code, such as a service that takes a
  /// `Ref`.
  final Set<String> lendsItsRef = {};
  final List<NamedProviderUse> usesOfLentRefs = [];
  final List<String> unreadable = [];

  @override
  void visitVariableDeclaration(VariableDeclaration node) {
    final create = node.initializer;
    final kind = switch (create) {
      MethodInvocation(target: SimpleIdentifier(:final name)) => name,
      MethodInvocation(:final methodName, target: null) => methodName.name,
      _ => '',
    };
    if (create is! MethodInvocation || !_isKindOfProvider(kind)) {
      super.visitVariableDeclaration(node);

      return;
    }

    final className = _classNameOf(node);
    final name = [?className, node.name.lexeme].join('.');
    final body = create.argumentList.arguments.firstOrNull;
    if (!_readableKinds.contains(kind)) {
      unreadable.add('$name is a $kind');
    } else if (body is FunctionExpression) {
      final uses = ProviderUsesCollector.ofCreate(body, className: className);
      usesByProvider[name] = uses.found;
      if (uses.lendsRef) lendsItsRef.add(name);
    } else {
      usesByProvider[name] = [];
      lendsItsRef.add(name);
    }
  }

  @override
  void visitMethodDeclaration(MethodDeclaration node) {
    _collectLentRefsIn(node.body, node.parameters, node);
    super.visitMethodDeclaration(node);
  }

  @override
  void visitFunctionDeclaration(FunctionDeclaration node) {
    final function = node.functionExpression;
    _collectLentRefsIn(function.body, function.parameters, node);
    super.visitFunctionDeclaration(node);
  }

  void _collectLentRefsIn(
    FunctionBody body,
    FormalParameterList? parameters,
    AstNode owner,
  ) {
    final fields = owner.thisOrAncestorOfType<ClassDeclaration>()?.body;
    final names = {
      ...?parameters?.parameters.where(_isRef).map((p) => p.name?.lexeme),
      if (fields is BlockClassBody)
        for (final field in fields.members.whereType<FieldDeclaration>())
          if (_isRefType(field.fields.type))
            for (final variable in field.fields.variables) variable.name.lexeme,
    };
    for (final name in names.nonNulls) {
      final uses = ProviderUsesCollector(
        refName: name,
        className: _classNameOf(owner),
      );
      body.accept(uses);
      usesOfLentRefs.addAll(uses.found);
    }
  }

  bool _isKindOfProvider(String name) =>
      _readableKinds.contains(name) ||
      name.endsWith('NotifierProvider') ||
      name == 'StateProvider';

  bool _isRef(FormalParameter parameter) => _isRefType(parameter.type);

  bool _isRefType(TypeAnnotation? type) =>
      type is NamedType && type.name.lexeme == 'Ref';

  String? _classNameOf(AstNode node) => switch (node
      .thisOrAncestorOfType<ClassDeclaration>()
      ?.namePart
      .typeName
      .lexeme) {
    final name?
        when node.thisOrAncestorOfType<FieldDeclaration>() != null ||
            node is MethodDeclaration =>
      name,
    _ => null,
  };
}
