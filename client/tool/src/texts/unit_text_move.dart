import 'package:analyzer/dart/analysis/results.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/element/nullability_suffix.dart';
import 'package:collection/collection.dart';

import 'arabic_literal.dart';
import 'const_removal.dart';
import 'enum_label_move.dart';
import 'queryable_label_move.dart';
import 'source_edits.dart';
import 'text_index.dart';
import 'text_plan.dart';
import 'texts_anchor_finder.dart';

typedef _Move = ({ArabicLiteral literal, TextEntry entry, TextsAnchor? anchor});
typedef _Root = ({String expression, bool isNamespace});

/// Moves the texts of one file: each Arabic literal whose text has a key
/// becomes a read of that key. [left] names the literals it could not move.
class UnitTextMove {
  static const _localName = 'texts';
  static const _Root _global = (expression: 't', isNamespace: false);

  static bool _isConstContext(AstNode node) =>
      node is FormalParameter ||
      node is Annotation ||
      node is EnumConstantDeclaration ||
      node is ConstantPattern;

  static String _namespaceOf(String path) => path.split('.').first;

  final ResolvedUnitResult _unit;
  final TextIndex _index;
  final TextPlan _plan;
  final String _pathInFeature;
  final bool _movesOnlyQueryableLabels;
  final SourceEdits _edits = SourceEdits();
  final Map<StringLiteral, _Move> _moves = {};
  final Map<StringLiteral, _Root> _rootOf = {};
  final List<String> left = [];

  UnitTextMove(
    this._unit,
    this._index,
    this._plan, {
    required this._pathInFeature,
    this._movesOnlyQueryableLabels = false,
  });

  /// The new source, or `null` when nothing moves.
  String? run() {
    final movedLabels = {
      if (!_movesOnlyQueryableLabels)
        for (final declaration
            in _unit.unit.declarations.whereType<EnumDeclaration>())
          ...EnumLabelMove(declaration, _index, _edits, _unit.content).move(),
    };
    for (final literal in ArabicLiteral.allIn(_unit.unit)) {
      if (movedLabels.contains(literal.node)) continue;
      if (QueryableLabelMove(literal, _index, _edits, _unit.content).move()) {
        continue;
      }
      if (_movesOnlyQueryableLabels) continue;
      if (_plan.stays(literal.template, path: _pathInFeature)) continue;
      if (_moveOf(literal) case final move?) _moves[literal.node] = move;
    }
    _nameTextsOfAnchors();
    _moves.values.where(_isOutermost).forEach(_replace);

    return _edits.isEmpty ? null : _edits.appliedTo(_unit.content);
  }

  _Move? _moveOf(ArabicLiteral literal) {
    final entry = _entryOf(literal);
    if (entry == null) return null;

    final constContext = literal.node.thisOrAncestorMatching(_isConstContext);
    if (constContext != null) {
      return _leave(literal, 'in a ${constContext.runtimeType}');
    }

    final arguments = <String, String>{};
    for (final (index, parameter) in entry.parameters.indexed) {
      final argument = literal.arguments[index];
      final type = argument.staticType;
      if (type?.nullabilitySuffix != NullabilitySuffix.none ||
          (parameter.type != 'Object' && '$type' != parameter.type)) {
        return _leave(literal, '${parameter.name} is a $type');
      }
      final source = argument.toSource();
      if (arguments.putIfAbsent(parameter.name, () => source) != source) {
        return _leave(literal, '${parameter.name} has two values');
      }
    }

    final anchor = _plan.readsGlobalTexts(_pathInFeature)
        ? null
        : TextsAnchorFinder.anchorOf(literal.node);
    if (anchor == null && _declaresT(literal.node)) {
      return _leave(literal, 't is taken');
    }

    return (literal: literal, entry: entry, anchor: anchor);
  }

  TextEntry? _entryOf(ArabicLiteral literal) {
    final entries = _index.entriesOf(literal.template);
    final chosen = _plan.keyFor(literal.template, path: _pathInFeature);
    if (chosen != null) {
      final entry = entries.firstWhereOrNull((entry) => entry.path == chosen);
      if (entry == null) _leave(literal, '$chosen has another text');

      return entry;
    }
    if (entries.length == 1) return entries.single;

    _leave(
      literal,
      entries.isEmpty
          ? 'has no key'
          : 'has ${entries.map((entry) => entry.path).join(', ')}',
    );

    return null;
  }

  _Move? _leave(ArabicLiteral literal, String reason) {
    final location = _unit.lineInfo.getLocation(literal.node.offset);
    left.add('${location.lineNumber}: "${literal.template}" $reason');

    return null;
  }

  bool _declaresT(AstNode node) {
    final member = node.thisOrAncestorOfType<ClassMember>();

    return member != null &&
        RegExp(r'(\(|, |final |var )t(\)|,| =| in )').hasMatch('$member');
  }

  void _nameTextsOfAnchors() {
    final movesByBody = _moves.values.groupListsBy((move) => move.anchor?.body);
    for (final MapEntry(key: body, value: moves) in movesByBody.entries) {
      if (body == null) continue;

      final namespaces = {
        for (final move in moves) _namespaceOf(move.entry.path),
      };
      final namespace = namespaces.singleOrNull;
      final value = [
        'Translations.of(${moves.first.anchor?.context})',
        ?namespace,
      ].join('.');
      final isDeclared = '$body'.contains('$_localName = $value;');
      final isTaken =
          !isDeclared && RegExp('\\b$_localName\\b').hasMatch('$body');
      final isReadOnce = moves.singleOrNull?.anchor?.isInline ?? false;
      final usesLocal = isDeclared || (!isTaken && !isReadOnce);
      if (usesLocal && !isDeclared) {
        _declareIn(body, 'final $_localName = $value;');
      }
      for (final move in moves) {
        _rootOf[move.literal.node] = (
          expression: usesLocal ? _localName : value,
          isNamespace: namespace != null,
        );
      }
    }
  }

  void _declareIn(FunctionBody body, String declaration) {
    switch (body) {
      case BlockFunctionBody(:final block):
        final isFollowedByVariable =
            block.statements.firstOrNull is VariableDeclarationStatement;
        _edits.insert(
          block.leftBracket.end,
          '\n$declaration${isFollowedByVariable ? '' : '\n'}',
        );

      case ExpressionFunctionBody(:final functionDefinition, :final semicolon):
        _edits.replace(
          functionDefinition.offset,
          functionDefinition.end,
          '{\n$declaration\n\nreturn ',
        );
        if (semicolon == null) {
          _edits.insert(body.end, ';\n}');
        } else {
          _edits.insert(semicolon.end, '\n}');
        }

      case EmptyFunctionBody() || NativeFunctionBody():
        break;
    }
  }

  bool _isOutermost(_Move move) =>
      move.literal.node.thisOrAncestorMatching(
        (node) => node != move.literal.node && _moves.containsKey(node),
      ) ==
      null;

  void _replace(_Move move) {
    _edits
      ..replaceNode(move.literal.node, _readOf(move))
      ..removeConstsAround(move.literal.node);
  }

  String _readOf(_Move move) {
    final root = _rootOf[move.literal.node] ?? _global;
    final path = [
      root.expression,
      ...move.entry.path.split('.').skip(root.isNamespace ? 1 : 0),
    ].join('.');
    if (move.entry.parameters.isEmpty) return path;

    final arguments = {
      for (final (index, parameter) in move.entry.parameters.indexed)
        parameter.name: _rewritten(move.literal.arguments[index]),
    };

    return '$path(${arguments.entries.map((e) => '${e.key}: ${e.value}').join(', ')})';
  }

  String _rewritten(Expression expression) {
    final nested = SourceEdits();
    for (final literal in ArabicLiteral.allIn(expression)) {
      final move = _moves[literal.node];
      if (move == null) continue;
      final isNestedDeeper = _moves.keys.any(
        (other) =>
            other != literal.node &&
            other.offset >= expression.offset &&
            other.end <= expression.end &&
            other.offset < literal.node.offset &&
            other.end > literal.node.end,
      );
      if (isNestedDeeper) continue;
      nested.replace(
        literal.node.offset - expression.offset,
        literal.node.end - expression.offset,
        _readOf(move),
      );
    }

    return nested.appliedTo(
      _unit.content.substring(expression.offset, expression.end),
    );
  }
}
