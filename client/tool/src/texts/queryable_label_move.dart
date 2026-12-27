import 'package:analyzer/dart/ast/ast.dart';
import 'package:collection/collection.dart';

import 'arabic_literal.dart';
import 'source_edits.dart';
import 'text_index.dart';

/// Drops the `label:` of `@Queryable` and `@QueryableField` when the texts of
/// the feature hold it where the generated code reads it.
class QueryableLabelMove {
  static const _annotations = {'Queryable', 'QueryableField'};

  static String _lowerFirst(String name) =>
      name[0].toLowerCase() + name.substring(1);

  static String _upperFirst(String name) =>
      name[0].toUpperCase() + name.substring(1);

  static String? _keyOf(Annotation annotation) {
    final className = switch (annotation
        .thisOrAncestorOfType<CompilationUnitMember>()) {
      ClassDeclaration(:final namePart) ||
      EnumDeclaration(:final namePart) => namePart.typeName.lexeme,
      _ => null,
    };
    if (className == null) return null;

    final member = switch (annotation.parent) {
      FieldDeclaration(:final fields) => fields.variables.first.name.lexeme,
      MethodDeclaration(:final name) => name.lexeme,
      _ => 'title',
    };
    final key = member.endsWith(r'$')
        ? 'k${_upperFirst(member.substring(0, member.length - 1))}'
        : member;

    return '${_lowerFirst(className)}Fields.$key';
  }

  final ArabicLiteral _literal;
  final TextIndex _index;
  final SourceEdits _edits;
  final String _source;

  QueryableLabelMove(this._literal, this._index, this._edits, this._source);

  bool move() {
    final annotation = _literal.node.thisOrAncestorOfType<Annotation>();
    final arguments = annotation?.arguments;
    final isQueryable = _annotations.contains(
      annotation?.name.name.split('.').first,
    );
    if (annotation == null || arguments == null || !isQueryable) return false;

    final key = _keyOf(annotation);
    final hasText = _index
        .entriesOf(_literal.template)
        .any((entry) => entry.path.split('.').skip(1).join('.') == key);
    if (!hasText) return false;

    final kept = arguments.arguments.whereNot(
      (argument) =>
          argument is NamedArgument &&
          argument.argumentExpression == _literal.node,
    );
    _edits.replaceNode(
      arguments,
      '(${kept.map((node) => _source.substring(node.offset, node.end)).join(', ')})',
    );

    return true;
  }
}
