import 'package:analyzer/dart/ast/ast.dart';
import 'package:collection/collection.dart';

import 'source_edits.dart';

/// Moves the initializers of a State's eager fields into initState, the first
/// place where a State has its ref.
class EagerFieldEdits {
  final SourceEdits _source;
  final ClassDeclaration _state;

  EagerFieldEdits(this._source, this._state);

  void assignInInitState(List<FieldDeclaration> fieldsThatReadRef) {
    final eager = {
      for (final field in fieldsThatReadRef)
        if (field.fields.lateKeyword == null) field,
    };
    if (eager.isEmpty) return;

    final assignments = [
      for (final field in eager) ...field.fields.variables.map(_assignmentOf),
    ];
    for (final field in eager) {
      _source.insert(field.fields.offset, 'late ');
    }
    _insertInInitState(assignments.join('\n'));
  }

  String _assignmentOf(VariableDeclaration variable) {
    final initializer = variable.initializer;
    if (initializer == null) throw StateError('No initializer in $variable');

    final value = _source.renderAndConsume(initializer.offset, initializer.end);
    _source.replace(variable.name.end, initializer.end, '');
    if (variable.parent case final VariableDeclarationList list
        when list.type == null) {
      final type = variable.declaredFragment?.element.type.getDisplayString();
      _source.insert(variable.name.offset, '$type ');
    }

    return '${variable.name.lexeme} = $value;';
  }

  void _insertInInitState(String assignments) {
    final methods = _state.body.members.whereType<MethodDeclaration>();
    final initState = methods.firstWhereOrNull(
      (method) => method.name.lexeme == 'initState',
    );
    if (initState?.body case BlockFunctionBody(:final block)) {
      final superCall = block.statements.firstWhereOrNull(
        (statement) => statement.toSource() == 'super.initState();',
      );
      _source.insert(
        superCall?.end ?? block.leftBracket.end,
        '\n$assignments\n',
      );
    } else {
      _source.insert(
        methods.first.offset,
        '@override\nvoid initState() {\nsuper.initState();\n'
        '$assignments\n}\n\n',
      );
    }
  }
}
