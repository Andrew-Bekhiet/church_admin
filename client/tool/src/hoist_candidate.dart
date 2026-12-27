import 'package:analyzer/dart/analysis/results.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/element/element.dart';

import 'locator_expression.dart';

typedef CallSite = ({
  ResolvedUnitResult unit,
  AstNode node,
  ArgumentList? arguments,
});

class HoistCandidate {
  static String constructorKeyOf(ConstructorElement constructor) {
    final base = constructor.baseElement;

    return '${base.library.uri}#${base.enclosingElement.name}.${base.name}';
  }

  static String? parameterKeyOf(FormalParameterElement? parameter) {
    final base = parameter?.baseElement;
    final constructor = base?.enclosingElement;

    return constructor is ConstructorElement
        ? '${constructorKeyOf(constructor)}(${base?.name})'
        : null;
  }

  final String key;
  final ResolvedUnitResult unit;
  final ConstructorDeclaration constructor;
  final FormalParameter declaration;
  final LocatorExpression? fallback;
  final BinaryExpression? fallbackUse;
  final String? forwardsTo;

  String get name => declaration.name?.lexeme ?? '';

  String get constructorKey => key.substring(0, key.indexOf('('));

  String get location =>
      '${unit.path}:${unit.lineInfo.getLocation(declaration.offset).lineNumber}';

  HoistCandidate.seed({
    required this.key,
    required this.unit,
    required this.constructor,
    required this.declaration,
    required LocatorExpression this.fallback,
    required BinaryExpression this.fallbackUse,
  }) : forwardsTo = null;

  HoistCandidate.forwarder({
    required this.key,
    required this.unit,
    required this.constructor,
    required this.declaration,
    required String this.forwardsTo,
  }) : fallback = null,
       fallbackUse = null;
}
