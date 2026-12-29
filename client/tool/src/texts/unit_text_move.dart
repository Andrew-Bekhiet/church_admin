import 'package:analyzer/dart/analysis/results.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/element/nullability_suffix.dart';
import 'package:collection/collection.dart';

import 'arabic_literal.dart';
import 'const_removal.dart';
import 'enum_label_move.dart';
import 'enum_labels_read_in_presentation.dart';
import 'label_read.dart';
import 'queryable_label_move.dart';
import 'source_edits.dart';
import 'text_index.dart';
import 'text_plan.dart';
import 'texts_anchor_finder.dart';

typedef _Move = ({
  Expression node,
  String path,
  Map<String, Expression> arguments,
  TextsAnchor? anchor,
});
typedef _Root = ({String expression, bool isNamespace});

/// Moves the texts of one file: each Arabic literal whose text has a key, and
/// each read of an enum's label, becomes a read of that key. [left] names the
/// literals it could not move.
class UnitTextMove {
  static const _localName = 'texts';
  static const _numberType = 'wholeNumber';
  static const _digitsGetter = 'inArabicDigits';
  static const _Root _global = (expression: 't', isNamespace: false);

  static bool _isConstContext(AstNode node) =>
      node is FormalParameter ||
      node is Annotation ||
      node is EnumConstantDeclaration ||
      node is ConstantPattern;

  static Expression _numberWrittenBy(Expression digits) => switch (digits) {
    PropertyAccess(:final target?, propertyName: SimpleIdentifier(:final name))
        when name == _digitsGetter =>
      target.unParenthesized,
    PrefixedIdentifier(:final prefix, identifier: SimpleIdentifier(:final name))
        when name == _digitsGetter =>
      prefix,
    _ => digits,
  };

  static String _namespaceOf(String path) => path.split('.').first;

  final ResolvedUnitResult _unit;
  final TextIndex _index;
  final TextPlan _plan;
  final EnumLabelsReadInPresentation _labels;
  final String _pathInFeature;
  final bool _movesOnlyQueryableLabels;
  final SourceEdits _edits = SourceEdits();
  final Map<Expression, _Move> _moves = {};
  final Map<Expression, _Root> _rootOf = {};
  final List<String> left = [];

  UnitTextMove(
    this._unit,
    this._index,
    this._plan,
    this._labels, {
    required this._pathInFeature,
    this._movesOnlyQueryableLabels = false,
  });

  /// The new source, or `null` when nothing moves.
  String? run() {
    _collectLiterals();

    return _rewrittenSource();
  }

  /// [run] for a file of another feature, whose own texts stay.
  String? runForLabelsOnly() {
    _collectLabelReads();

    return _rewrittenSource();
  }

  void _collectLiterals() {
    final movedLabels = {
      if (!_movesOnlyQueryableLabels)
        for (final declaration
            in _unit.unit.declarations.whereType<EnumDeclaration>())
          ...EnumLabelMove(
            declaration,
            _index,
            _edits,
            _unit.content,
          ).move(_labels),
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
    if (!_movesOnlyQueryableLabels) _collectLabelReads();
  }

  void _collectLabelReads() {
    for (final read in LabelRead.allIn(_unit.unit)) {
      if ((read.node, read.target, _labels.textsOf(read.field)) case (
        final node?,
        final target?,
        final texts?,
      )) {
        _moves[node] = (
          node: node,
          path: texts.path,
          arguments: {texts.parameter: target},
          anchor: _anchorOf(node),
        );
      }
    }
  }

  TextsAnchor? _anchorOf(AstNode node) => _plan.readsGlobalTexts(_pathInFeature)
      ? null
      : TextsAnchorFinder.anchorOf(node);

  String? _rewrittenSource() {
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

    final arguments = <String, Expression>{};
    for (final (index, parameter) in entry.parameters.indexed) {
      final isNumber = parameter.type == _numberType;
      final interpolated = literal.arguments[index];
      final argument = isNumber ? _numberWrittenBy(interpolated) : interpolated;
      final type = argument.staticType;
      final expectedType = isNumber ? 'int' : parameter.type;
      if (type?.nullabilitySuffix != NullabilitySuffix.none ||
          (expectedType != 'Object' && '$type' != expectedType)) {
        return _leave(literal, '${parameter.name} is a $type');
      }
      final known = arguments.putIfAbsent(parameter.name, () => argument);
      if (known.toSource() != argument.toSource()) {
        return _leave(literal, '${parameter.name} has two values');
      }
    }

    final anchor = _anchorOf(literal.node);
    if (anchor == null && _declaresT(literal.node)) {
      return _leave(literal, 't is taken');
    }

    return (
      node: literal.node,
      path: entry.path,
      arguments: arguments,
      anchor: anchor,
    );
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
        for (final move in moves) _namespaceOf(move.path),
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
        _rootOf[move.node] = (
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
      move.node.thisOrAncestorMatching(
        (node) => node != move.node && _moves.containsKey(node),
      ) ==
      null;

  void _replace(_Move move) {
    _edits
      ..replaceNode(move.node, _readOf(move))
      ..removeConstsAround(move.node);
  }

  String _readOf(_Move move) {
    final root = _rootOf[move.node] ?? _global;
    final path = [
      root.expression,
      ...move.path.split('.').skip(root.isNamespace ? 1 : 0),
    ].join('.');
    if (move.arguments.isEmpty) return path;

    final arguments = [
      for (final MapEntry(key: name, value: argument) in move.arguments.entries)
        '$name: ${_rewritten(argument)}',
    ];

    return '$path(${arguments.join(', ')})';
  }

  String _rewritten(Expression expression) {
    final nested = SourceEdits();
    final inside = _moves.values.where(
      (move) =>
          move.node.offset >= expression.offset &&
          move.node.end <= expression.end,
    );
    for (final move in inside) {
      final isNestedDeeper = inside.any(
        (other) =>
            other != move &&
            other.node.offset <= move.node.offset &&
            other.node.end >= move.node.end,
      );
      if (isNestedDeeper) continue;
      nested.replace(
        move.node.offset - expression.offset,
        move.node.end - expression.offset,
        _readOf(move),
      );
    }

    return nested.appliedTo(
      _unit.content.substring(expression.offset, expression.end),
    );
  }
}
