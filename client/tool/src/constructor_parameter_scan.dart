import 'package:analyzer/dart/analysis/results.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';

import 'evaluation_order.dart';
import 'hoist_candidate.dart';
import 'locator_expression.dart';

class ConstructorParameterScan extends RecursiveAstVisitor<void> {
  final ResolvedUnitResult _unit;
  final List<HoistCandidate> candidates = [];
  final Map<String, String> residue = {};
  final Map<String, List<CallSite>> callSites = {};
  final Map<Element, List<SimpleIdentifier>> _references = {};
  final List<(BinaryExpression, LocatorExpression)> _fallbacks = [];

  ConstructorParameterScan(this._unit);

  @override
  void visitConstructorDeclaration(ConstructorDeclaration node) {
    _references.clear();
    _fallbacks.clear();
    super.visitConstructorDeclaration(node);
    for (final (use, fallback) in _fallbacks) {
      if (_isOfWidget(node)) {
        _addResidue(use, 'a widget reads its ref instead');
      } else {
        _addSeedOrResidue(node, use, fallback);
      }
    }
    for (final parameter in node.parameters.parameters) {
      _maybeAddForwarder(node, parameter);
    }
    _fallbacks.clear();
  }

  @override
  void visitSimpleIdentifier(SimpleIdentifier node) {
    final isInDocComment = node.thisOrAncestorOfType<Comment>() != null;
    if (node.element case final FormalParameterElement parameter
        when !isInDocComment) {
      (_references[parameter.baseElement] ??= []).add(node);
    }
    super.visitSimpleIdentifier(node);
  }

  @override
  void visitBinaryExpression(BinaryExpression node) {
    final fallback = node.operator.type == TokenType.QUESTION_QUESTION
        ? LocatorExpression.tryParse(node.rightOperand)
        : null;
    if (fallback != null) {
      if (node.thisOrAncestorOfType<ConstructorDeclaration>() == null) {
        _addResidue(node, 'not inside a constructor');
      } else {
        _fallbacks.add((node, fallback));
      }
    }
    super.visitBinaryExpression(node);
  }

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    _addCallSite(node.constructorName.element, node, node.argumentList);
    super.visitInstanceCreationExpression(node);
  }

  @override
  void visitSuperConstructorInvocation(SuperConstructorInvocation node) {
    _addCallSite(node.element, node, node.argumentList);
    super.visitSuperConstructorInvocation(node);
  }

  @override
  void visitRedirectingConstructorInvocation(
    RedirectingConstructorInvocation node,
  ) {
    _addCallSite(node.element, node, node.argumentList);
    super.visitRedirectingConstructorInvocation(node);
  }

  @override
  void visitDotShorthandConstructorInvocation(
    DotShorthandConstructorInvocation node,
  ) {
    _addCallSite(node.element, node, node.argumentList);
    super.visitDotShorthandConstructorInvocation(node);
  }

  @override
  void visitConstructorReference(ConstructorReference node) {
    _addCallSite(node.constructorName.element, node, null);
    super.visitConstructorReference(node);
  }

  bool _isOfWidget(ConstructorDeclaration constructor) =>
      constructor.declaredFragment?.element.enclosingElement.allSupertypes.any(
        (type) => type.element.name == 'Widget',
      ) ??
      false;

  void _addSeedOrResidue(
    ConstructorDeclaration constructor,
    BinaryExpression use,
    LocatorExpression fallback,
  ) {
    final element = switch (use.leftOperand) {
      SimpleIdentifier(element: final FormalParameterElement parameter) =>
        parameter,
      _ => null,
    };
    final declaration = constructor.parameters.parameters
        .where(
          (parameter) =>
              element != null &&
              parameter.declaredFragment?.element.baseElement ==
                  element.baseElement,
        )
        .firstOrNull;
    final reason =
        _declarationProblemOf(declaration) ??
        _useProblemOf(element, use, fallback, constructor);
    final key = HoistCandidate.parameterKeyOf(element);
    if (reason != null || declaration == null || key == null) {
      _addResidue(use, reason ?? 'parameter has no key');

      return;
    }
    candidates.add(
      HoistCandidate.seed(
        key: key,
        unit: _unit,
        constructor: constructor,
        declaration: declaration,
        fallback: fallback,
        fallbackUse: use,
      ),
    );
  }

  String? _declarationProblemOf(FormalParameter? declaration) =>
      switch (declaration) {
        null => 'left operand is not a parameter of this constructor',
        FormalParameter() when declaration is! RegularFormalParameter =>
          'parameter is not a plain typed parameter',
        FormalParameter(type: TypeAnnotation(question: null) || null) =>
          'parameter type is not nullable',
        FormalParameter(defaultClause: _?) => 'parameter has a default value',
        FormalParameter(isOptionalPositional: true) =>
          'parameter is optional positional',
        _ => null,
      };

  String? _useProblemOf(
    FormalParameterElement? element,
    BinaryExpression use,
    LocatorExpression fallback,
    ConstructorDeclaration constructor,
  ) {
    if (_references[element?.baseElement]?.length != 1) {
      return 'parameter is read more than once';
    }
    if (fallback.problems.isNotEmpty) {
      return 'fallback is not self-contained: ${fallback.problems.join(', ')}';
    }
    if (!EvaluationOrder.isUnconditional(use, constructor)) {
      return 'fallback is evaluated conditionally or lazily';
    }

    return null;
  }

  void _maybeAddForwarder(
    ConstructorDeclaration constructor,
    FormalParameter parameter,
  ) {
    final element = parameter.declaredFragment?.element;
    final target = switch (parameter) {
      SuperFormalParameter(isOptionalPositional: false) =>
        HoistCandidate.parameterKeyOf(
          (element as SuperFormalParameterElement?)?.superConstructorParameter,
        ),
      RegularFormalParameter(
        type: TypeAnnotation(question: _?),
        defaultClause: null,
        isOptionalPositional: false,
      ) =>
        _forwardedParameterKey(constructor, element),
      _ => null,
    };
    final key = HoistCandidate.parameterKeyOf(element);
    if (target == null || key == null) return;

    candidates.add(
      HoistCandidate.forwarder(
        key: key,
        unit: _unit,
        constructor: constructor,
        declaration: parameter,
        forwardsTo: target,
      ),
    );
  }

  String? _forwardedParameterKey(
    ConstructorDeclaration constructor,
    FormalParameterElement? element,
  ) {
    final references =
        _references[element?.baseElement] ?? const <SimpleIdentifier>[];
    if (references.length != 1) return null;

    final reference = references.single;
    final argument = switch (reference.parent) {
      final NamedArgument named => named,
      ArgumentList() => reference,
      _ => null,
    };
    if (argument == null ||
        !EvaluationOrder.isUnconditional(reference, constructor)) {
      return null;
    }

    return HoistCandidate.parameterKeyOf(argument.correspondingParameter);
  }

  void _addCallSite(
    ConstructorElement? constructor,
    AstNode node,
    ArgumentList? arguments,
  ) {
    if (constructor == null) return;

    (callSites[HoistCandidate.constructorKeyOf(constructor)] ??= []).add((
      unit: _unit,
      node: node,
      arguments: arguments,
    ));
  }

  void _addResidue(AstNode node, String reason) {
    final line = _unit.lineInfo.getLocation(node.offset).lineNumber;
    residue['${_unit.path}:$line'] = '$reason: ${node.toSource()}';
  }
}
