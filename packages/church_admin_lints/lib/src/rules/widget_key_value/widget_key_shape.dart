import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/element/type.dart';

abstract final class WidgetKeyShape {
  static const keysSuffix = 'Keys';
  static const keysSupertype = 'WidgetKeys';

  static bool isKeyType(DartType? type) =>
      type is InterfaceType &&
      (type.element.name == 'Key' ||
          type.allSupertypes.any(
            (supertype) => supertype.element.name == 'Key',
          ));

  static bool isKeysCompanion(ClassDeclaration node) {
    final name = node.namePart.typeName.lexeme;

    return name.endsWith(keysSuffix) && name != keysSupertype;
  }

  static bool isRecordKeyOf(
    Expression? value, {
    required String className,
    required String memberName,
  }) {
    if (value is! InstanceCreationExpression) return false;
    if (value.constructorName.type.name.lexeme != 'ValueKey') return false;
    final arguments = value.argumentList.arguments;
    if (arguments.length != 1) return false;
    final record = arguments.single;
    if (record is! RecordLiteral || record.fields.length < 2) return false;

    final typeName = switch (record.fields.first) {
      TypeLiteral(:final type) => type.name.lexeme,
      SimpleIdentifier(:final name) => name,
      _ => null,
    };
    final symbol = switch (record.fields[1]) {
      SymbolLiteral(:final components) =>
        components.map((token) => token.lexeme).join('.'),
      _ => null,
    };

    return typeName == className && symbol == memberName;
  }

  static bool isStringKey(Expression? value) =>
      value is InstanceCreationExpression &&
      const {
        'Key',
        'ValueKey',
      }.contains(value.constructorName.type.name.lexeme) &&
      value.constructorName.name == null &&
      value.argumentList.arguments.length == 1 &&
      value.argumentList.arguments.single is StringLiteral;
}
