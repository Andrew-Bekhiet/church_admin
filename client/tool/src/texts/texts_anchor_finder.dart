import 'package:analyzer/dart/ast/ast.dart';

typedef TextsAnchor = ({FunctionBody body, String context, bool isInline});

/// Finds the outermost function around a text that has a `BuildContext`, so the
/// texts are read once, while the widget is certainly mounted.
class TextsAnchorFinder {
  static const _contextType = 'BuildContext';
  static const _unmountedMembers = {'initState', 'dispose', 'deactivate'};

  static bool _isState(ClassDeclaration declaration) =>
      declaration.declaredFragment?.element.allSupertypes.any(
        (type) => type.element.name == 'State',
      ) ??
      false;

  static String? _contextParameterOf(FormalParameterList? parameters) {
    for (final parameter
        in parameters?.parameters ?? const <FormalParameter>[]) {
      final element = parameter.declaredFragment?.element;
      if (element?.type.element?.name != _contextType) continue;
      if (element?.name case final name? when !name.startsWith('_')) {
        return name;
      }
    }

    return null;
  }

  static TextsAnchor? anchorOf(AstNode text) {
    TextsAnchor? outermost;
    bool isInCallback = false;
    for (
      AstNode? node = text.parent;
      node != null && node is! CompilationUnitMember;
      node = node.parent
    ) {
      final (body, context) = switch (node) {
        FunctionExpression(:final body, :final parameters) => (
          body,
          _contextParameterOf(parameters),
        ),
        MethodDeclaration(:final body, :final parameters) => (
          body,
          _contextParameterOf(parameters) ??
              (_mayUseStateContext(node) ? 'context' : null),
        ),
        _ => (null, null),
      };
      if (body == null) continue;

      if (context == null || body.isAsynchronous) isInCallback = true;
      if (context != null) {
        outermost = (body: body, context: context, isInline: !isInCallback);
      }
    }

    return outermost;
  }

  static bool _mayUseStateContext(MethodDeclaration method) {
    final declaration = method.thisOrAncestorOfType<ClassDeclaration>();
    if (method.isStatic || declaration == null || !_isState(declaration)) {
      return false;
    }

    return !_namesReachedWhileUnmounted(declaration).contains(
      method.name.lexeme,
    );
  }

  static Set<String> _namesReachedWhileUnmounted(ClassDeclaration declaration) {
    final sources = {
      for (final member in declaration.body.members)
        if (member is MethodDeclaration) member.name.lexeme: '${member.body}',
    };
    final fields = [
      for (final member in declaration.body.members)
        if (member is FieldDeclaration) '$member',
    ].join('\n');
    final reached = {..._unmountedMembers};
    final pending = [
      fields,
      for (final name in _unmountedMembers) sources[name] ?? '',
    ];
    while (pending.isNotEmpty) {
      final source = pending.removeLast();
      for (final name in sources.keys) {
        if (RegExp('\\b$name\\b').hasMatch(source) && reached.add(name)) {
          pending.add(sources[name] ?? '');
        }
      }
    }

    return reached;
  }
}
