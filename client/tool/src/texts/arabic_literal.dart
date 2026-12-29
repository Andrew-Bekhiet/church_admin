import 'package:analyzer/dart/ast/ast.dart';

import 'arabic_literal_collector.dart';

/// A string in the code that holds Arabic, adjacent strings joined.
class ArabicLiteral {
  static final arabicScript = RegExp(r'[\u0600-\u06FF]');

  static List<ArabicLiteral> allIn(AstNode node) {
    final collector = ArabicLiteralCollector();
    node.accept(collector);

    return collector.found;
  }

  final StringLiteral node;
  final StringBuffer _template = StringBuffer();
  final List<Expression> arguments = [];

  /// The text with every interpolation written `{}`.
  String get template => '$_template';

  ArabicLiteral(this.node) {
    _add(node);
  }

  void _add(StringLiteral literal) {
    switch (literal) {
      case SimpleStringLiteral(:final value):
        _template.write(value);

      case AdjacentStrings(:final strings):
        strings.forEach(_add);

      case StringInterpolation(:final elements):
        for (final element in elements) {
          switch (element) {
            case InterpolationString(:final value):
              _template.write(value);

            case InterpolationExpression(:final expression):
              _template.write('{}');
              arguments.add(expression);
          }
        }
    }
  }
}
