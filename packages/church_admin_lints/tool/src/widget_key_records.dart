import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';

typedef _Edit = ({int offset, int end, String text});

/// Gives the string keys of every `<Widget>Keys` class the value
/// `ValueKey((<Widget>Keys, #member, …))`, and makes the class extend
/// `WidgetKeys`.
class WidgetKeyRecords {
  static const _barrel = 'package:church_admin/church_admin.dart';
  static const _widgetKeysLibrary =
      'package:church_admin/src/core/widgets/widget_keys.dart';

  const WidgetKeyRecords();

  String recordedIn(String source) {
    final unit = parseString(content: source, throwIfDiagnostics: false).unit;
    final edits = [
      for (final declaration in unit.declarations)
        if (declaration is ClassDeclaration && _isKeysClass(declaration)) ...[
          ..._headerEdits(declaration),
          for (final member in declaration.body.members)
            ..._memberEdits(member, declaration.namePart.typeName.lexeme),
        ],
    ];
    if (edits.isEmpty) return source;

    String result = source;
    for (final (:offset, :end, :text)
        in edits..sort((a, b) => b.offset.compareTo(a.offset))) {
      result = result.replaceRange(offset, end, text);
    }

    return _withWidgetKeysImported(result, unit);
  }

  bool _isKeysClass(ClassDeclaration declaration) {
    final name = declaration.namePart.typeName.lexeme;

    return name.endsWith('Keys') && name != 'WidgetKeys';
  }

  Iterable<_Edit> _headerEdits(ClassDeclaration declaration) sync* {
    if (declaration.extendsClause != null) return;

    final nameEnd = declaration.namePart.typeName.end;
    yield (offset: nameEnd, end: nameEnd, text: ' extends WidgetKeys');
  }

  Iterable<_Edit> _memberEdits(ClassMember member, String className) sync* {
    switch (member) {
      case FieldDeclaration(isStatic: true, :final fields):
        for (final variable in fields.variables) {
          yield* _keyEdits(
            variable.initializer,
            '$className, #${variable.name.lexeme}',
          );
        }
      case MethodDeclaration(
        isStatic: true,
        :final ExpressionFunctionBody body,
      ):
        yield* _keyEdits(
          body.expression,
          '$className, #${member.name.lexeme}',
          parameters: [
            for (final parameter
                in member.parameters?.parameters ?? const <FormalParameter>[])
              ?parameter.name?.lexeme,
          ],
        );
      default:
    }
  }

  Iterable<_Edit> _keyEdits(
    Expression? value,
    String record, {
    List<String> parameters = const [],
  }) sync* {
    final text = _stringOfKey(value);
    if (value == null || text == null) return;

    final interpolated = [
      if (text is StringInterpolation)
        for (final element in text.elements)
          if (element is InterpolationExpression) element.expression.toSource(),
    ];
    final rest = interpolated.isEmpty ? parameters : interpolated;
    yield (
      offset: value.offset,
      end: value.end,
      text: 'ValueKey((${[record, ...rest].join(', ')}))',
    );
  }

  StringLiteral? _stringOfKey(Expression? value) {
    final (String name, NodeList<Argument>? arguments) = switch (value) {
      InstanceCreationExpression(:final constructorName, :final argumentList) =>
        (constructorName.type.name.lexeme, argumentList.arguments),
      MethodInvocation(target: null, :final methodName, :final argumentList) =>
        (methodName.name, argumentList.arguments),
      _ => ('', null),
    };
    if (name != 'Key' && name != 'ValueKey') return null;

    return switch (arguments) {
      [final StringLiteral text] => text,
      _ => null,
    };
  }

  String _withWidgetKeysImported(String source, CompilationUnit before) {
    final imports = before.directives.whereType<ImportDirective>();
    final isImported = imports.any(
      (directive) => const {
        _barrel,
        _widgetKeysLibrary,
      }.contains(directive.uri.stringValue),
    );
    if (isImported || imports.isEmpty) return source;

    return source.replaceRange(
      imports.first.offset,
      imports.first.offset,
      "import '$_widgetKeysLibrary';\n",
    );
  }
}
