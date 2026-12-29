import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:church_admin_lints/src/rule_base/house_rule.dart';
import 'package:church_admin_lints/src/rules/widget_key_value/widget_key_shape.dart';

class WidgetKeyValueVisitor extends SimpleAstVisitor<void> {
  final HouseRule _rule;

  WidgetKeyValueVisitor(this._rule);

  @override
  void visitClassDeclaration(ClassDeclaration node) {
    final className = node.namePart.typeName.lexeme;
    final isKeysCompanion = WidgetKeyShape.isKeysCompanion(node);
    final extendsWidgetKeys =
        node.extendsClause?.superclass.name.lexeme ==
        WidgetKeyShape.keysSupertype;
    if (isKeysCompanion && !extendsWidgetKeys) {
      _rule.reportAtNode(
        node.namePart,
        arguments: [
          "'$className' must extend ${WidgetKeyShape.keysSupertype}.",
        ],
      );
    }

    for (final member in node.body.members) {
      switch (member) {
        case FieldDeclaration(isStatic: true, :final fields):
          for (final variable in fields.variables) {
            _checkField(variable, className, isKeysCompanion);
          }
        case MethodDeclaration(isStatic: true, :final returnType?)
            when WidgetKeyShape.isKeyType(returnType.type):
          _checkMethod(member, className, isKeysCompanion);
        default:
      }
    }
  }

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    if (!WidgetKeyShape.isStringKey(node)) return;
    _rule.reportAtNode(
      node,
      arguments: [
        '$node is a string key, and two string keys can be equal.',
      ],
    );
  }

  void _checkField(
    VariableDeclaration variable,
    String className,
    bool isKeysCompanion,
  ) {
    final type = variable.declaredFragment?.element.type;
    if (!WidgetKeyShape.isKeyType(type)) return;
    final memberName = variable.name.lexeme;

    if (!isKeysCompanion) {
      _reportKeyOutsideCompanion(variable, className, memberName);

      return;
    }

    _checkValue(variable.initializer ?? variable, className, memberName);
  }

  void _checkMethod(
    MethodDeclaration method,
    String className,
    bool isKeysCompanion,
  ) {
    final memberName = method.name.lexeme;
    if (!isKeysCompanion) {
      _reportKeyOutsideCompanion(method, className, memberName);

      return;
    }

    switch (method.body) {
      case ExpressionFunctionBody(:final expression):
        _checkValue(expression, className, memberName);
      case BlockFunctionBody(:final block):
        for (final statement in block.statements) {
          if (statement is ReturnStatement) {
            _checkValue(
              statement.expression ?? statement,
              className,
              memberName,
            );
          }
        }
      default:
    }
  }

  void _checkValue(AstNode value, String className, String memberName) {
    final expression = value is Expression ? value : null;
    final isRecordKey = WidgetKeyShape.isRecordKeyOf(
      expression,
      className: className,
      memberName: memberName,
    );
    if (isRecordKey || WidgetKeyShape.isStringKey(expression)) return;

    final problem =
        "'$className.$memberName' must be "
        'ValueKey(($className, #$memberName, …)).';
    _rule.reportAtNode(value, arguments: [problem]);
  }

  void _reportKeyOutsideCompanion(
    AstNode member,
    String className,
    String memberName,
  ) {
    _rule.reportAtNode(
      member,
      arguments: [
        "'$className.$memberName' is a static key outside a <Widget>Keys companion.",
      ],
    );
  }
}
