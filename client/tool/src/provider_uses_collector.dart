import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

/// A use as the source writes it. `possibleTargets` are the names that the
/// provider may have, the most exact first.
typedef NamedProviderUse = ({
  List<String> possibleTargets,
  bool isDependency,
  bool isLazy,
});

/// What a piece of code asks one ref for.
class ProviderUsesCollector extends RecursiveAstVisitor<void> {
  static const _dependingMethods = {'watch', 'listen'};
  static const _usingMethods = {
    ..._dependingMethods,
    'read',
    'refresh',
    'invalidate',
  };

  final String refName;
  final String? className;
  final List<NamedProviderUse> found = [];
  bool lendsRef = false;
  int _closureDepth = 0;

  ProviderUsesCollector({required this.refName, required this.className});

  factory ProviderUsesCollector.ofCreate(
    FunctionExpression create, {
    required String? className,
  }) {
    final collector = ProviderUsesCollector(
      refName:
          create.parameters?.parameters.firstOrNull?.name?.lexeme ??
          (throw StateError('A provider takes a ref: $create')),
      className: className,
    );
    create.body.accept(collector);

    return collector;
  }

  @override
  void visitFunctionExpression(FunctionExpression node) {
    _closureDepth++;
    super.visitFunctionExpression(node);
    _closureDepth--;
  }

  @override
  void visitMethodInvocation(MethodInvocation node) {
    final method = node.methodName.name;
    if (node.target case SimpleIdentifier(:final name)
        when name == refName && _usingMethods.contains(method)) {
      found.add((
        possibleTargets: _namesOf(node.argumentList.arguments.first),
        isDependency: _dependingMethods.contains(method),
        isLazy: _closureDepth > 0,
      ));
    }
    super.visitMethodInvocation(node);
  }

  @override
  void visitSimpleIdentifier(SimpleIdentifier node) {
    final parent = node.parent;
    final isTarget = parent is MethodInvocation && parent.target == node;
    final isMember =
        (parent is PropertyAccess && parent.propertyName == node) ||
        (parent is PrefixedIdentifier && parent.identifier == node) ||
        (parent is MethodInvocation && parent.methodName == node) ||
        parent is Label;
    if (node.name == refName && !isTarget && !isMember) lendsRef = true;
  }

  List<String> _namesOf(AstNode provider) => switch (provider) {
    SimpleIdentifier(:final name) => [
      if (className != null) '$className.$name',
      name,
    ],
    PrefixedIdentifier(:final prefix, :final identifier) => [
      '${prefix.name}.${identifier.name}',
      ..._namesOf(prefix),
    ],
    PropertyAccess(:final target?) => _namesOf(target),
    MethodInvocation(target: null, :final methodName) => _namesOf(methodName),
    MethodInvocation(
      :final target?,
      methodName: SimpleIdentifier(:final name),
    ) =>
      [
        '${target.toSource()}.$name',
        ..._namesOf(target),
      ],
    _ => [provider.toSource()],
  };
}
