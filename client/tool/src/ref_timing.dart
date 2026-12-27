import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/element/element.dart';

import 'await_ends.dart';
import 'method_uses.dart';

/// Whether code in a widget can run when the widget has left the tree, and with
/// it its ref: after an await, or in a closure that a route, another widget or a
/// stream keeps.
abstract final class RefTiming {
  static const _appPackage = 'package:church_admin/';
  static const _librariesThatCallAtOnce = {'dart:core', 'dart:collection'};

  static bool mayRunWithoutWidget(AstNode node) =>
      _isAfterAwait(node) || _isInKeptClosure(node);

  /// The function around [node] whose start can read the ref for it: the nearest
  /// one with a block that starts while the widget is in the tree, or else the
  /// method.
  static FunctionBody? bodyForLocal(AstNode node) {
    FunctionBody? outermost;
    for (
      FunctionBody? body = node.thisOrAncestorOfType<FunctionBody>();
      body != null;
      body = body.parent?.thisOrAncestorOfType<FunctionBody>()
    ) {
      if (mayRunWithoutWidget(body)) continue;
      if (body is BlockFunctionBody) return body;

      outermost = body;
    }

    return outermost;
  }

  /// Whether [node] is in a closure that a variable, a list or a record holds,
  /// so that nothing tells who runs it.
  static bool isInStoredClosure(AstNode node) =>
      _closuresAround(node).any((closure) => _argumentListOf(closure) == null);

  static bool isInMethodThatMayRunWithoutWidget(
    AstNode node, [
    Set<MethodDeclaration>? visited,
  ]) {
    final seen = visited ?? {};
    final method = node.thisOrAncestorOfType<MethodDeclaration>();
    if (method == null || !seen.add(method)) return false;

    final uses = MethodUses(method);
    method.thisOrAncestorOfType<ClassDeclaration>()?.accept(uses);

    return uses.tearOffs.any(_isKept) ||
        [...uses.invocations, ...uses.tearOffs].any(
          (use) =>
              mayRunWithoutWidget(use) ||
              isInMethodThatMayRunWithoutWidget(use, seen),
        );
  }

  static bool _isAfterAwait(AstNode node) {
    for (
      FunctionBody? body = node.thisOrAncestorOfType<FunctionBody>();
      body != null;
      body = body.parent?.thisOrAncestorOfType<FunctionBody>()
    ) {
      final awaits = AwaitEnds(body);
      body.accept(awaits);
      if (awaits.ends.any((end) => end <= node.offset)) return true;
    }

    return false;
  }

  static bool _isInKeptClosure(AstNode node) =>
      _closuresAround(node).any(_isKept);

  static Iterable<FunctionExpression> _closuresAround(AstNode node) sync* {
    for (
      FunctionExpression? closure = node
          .thisOrAncestorOfType<FunctionExpression>();
      closure != null;
      closure = closure.parent?.thisOrAncestorOfType<FunctionExpression>()
    ) {
      yield closure;
    }
  }

  static (ArgumentList, String)? _argumentListOf(AstNode function) {
    AstNode? parent = function.parent;
    String parameter = '';
    while (parent is ParenthesizedExpression ||
        parent is ConditionalExpression ||
        parent is BinaryExpression ||
        parent is NamedArgument) {
      if (parent is NamedArgument) parameter = parent.name.lexeme;
      parent = parent?.parent;
    }

    return parent is ArgumentList ? (parent, parameter) : null;
  }

  static bool _isKept(AstNode function) {
    final passedTo = _argumentListOf(function);
    if (passedTo == null) return true;

    final (arguments, parameter) = passedTo;

    // Our widgets call a builder in their own build. Only itemBuilder also goes
    // to the lists inside dialogs.
    final runsInBuild =
        parameter.endsWith('Builder') && parameter != 'itemBuilder';

    return switch (arguments.parent) {
      InstanceCreationExpression(:final constructorName) => !_runsWithWidget(
        constructorName.element,
        runsInBuild: runsInBuild,
      ),
      DotShorthandConstructorInvocation(:final element) => !_runsWithWidget(
        element,
        runsInBuild: runsInBuild,
      ),
      MethodInvocation(:final methodName) =>
        methodName.name != 'setState' &&
            !_librariesThatCallAtOnce.contains(
              '${methodName.element?.library?.uri}',
            ),
      _ => true,
    };
  }

  /// A widget of a package calls its callbacks while it is in the tree. One of
  /// ours may hand them to a dialog.
  static bool _runsWithWidget(
    ConstructorElement? constructor, {
    required bool runsInBuild,
  }) {
    final created = constructor?.baseElement.enclosingElement;

    return created != null &&
        created.allSupertypes.any((type) => type.element.name == 'Widget') &&
        (runsInBuild || !'${created.library.uri}'.startsWith(_appPackage));
  }
}
