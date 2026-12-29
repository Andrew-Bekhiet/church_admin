import 'package:analyzer/dart/analysis/results.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/element/element.dart';

import 'hoist_candidate.dart';
import 'hoist_plan.dart';
import 'source_edits.dart';

class HoistEdits {
  static const _namedOrder = [
    'required',
    'required_super',
    'default',
    'nullable',
    'super',
  ];

  final HoistPlan _plan;
  final Map<String, SourceEdits> edits = {};
  final Map<String, Set<String>> _imports = {};
  final Map<String, ResolvedUnitResult> _libraries = {};
  final Set<ConstructorDeclaration> _touched = {};
  final Set<ConstructorFieldInitializer> _removedInitializers = {};
  final Set<String> _hoistedKeys = {};
  final Map<ArgumentList, ({ResolvedUnitResult unit, List<String> texts})>
  _appended = {};
  int folded = 0;
  int inserted = 0;
  int replacedNulls = 0;
  int importsAdded = 0;

  HoistEdits(this._plan);

  void build(Map<String, ResolvedUnitResult> definingUnits) {
    _libraries.addAll(definingUnits);
    _hoistedKeys.addAll(_plan.fallbacks.keys);
    for (final candidate in _plan.hoisted) {
      _editDeclaration(candidate);
    }
    for (final MapEntry(:key, value: fixes) in _plan.argumentFixes.entries) {
      for (final fix in fixes) {
        _editArgument(_plan.hoistedByKey(key), fix);
      }
    }
    _appendArguments();
    for (final constructor in _touched) {
      _rebuildInitializers(constructor);
      _reorderNamedParameters(constructor);
    }
    _addImports();
  }

  SourceEdits _editsOf(ResolvedUnitResult unit) =>
      edits[unit.path] ??= SourceEdits(unit.content);

  void _editDeclaration(HoistCandidate candidate) {
    final declaration = candidate.declaration;
    final sourceEdits = _editsOf(candidate.unit);
    _touched.add(candidate.constructor);
    if (_foldedFieldOf(candidate) case (final initializer, final field)) {
      sourceEdits.replace(
        declaration.offset,
        declaration.end,
        '${declaration.isNamed ? 'required ' : ''}this.$field',
      );
      _removedInitializers.add(initializer);
      folded++;

      return;
    }
    if (declaration.type?.question case final question?) {
      sourceEdits.replace(question.offset, question.end, '');
    }
    if (declaration.isOptionalNamed) {
      sourceEdits.insert(
        declaration.firstTokenAfterCommentAndMetadata.offset,
        'required ',
      );
    }
    if (candidate.fallbackUse case final use?) {
      final parent = use.parent;
      final replaced = parent is ParenthesizedExpression ? parent : use;
      sourceEdits.replace(replaced.offset, replaced.end, candidate.name);
    }
  }

  (ConstructorFieldInitializer, String)? _foldedFieldOf(
    HoistCandidate candidate,
  ) {
    final initializer = candidate.fallbackUse?.parent;
    if (initializer is! ConstructorFieldInitializer ||
        candidate.declaration.metadata.isNotEmpty) {
      return null;
    }

    final field = initializer.fieldName.name;

    return field == '_${candidate.name}' || field == candidate.name
        ? (initializer, field)
        : null;
  }

  void _editArgument(HoistCandidate candidate, ArgumentFix fix) {
    final fallback = _plan.fallbackByKey(candidate.key);
    final sourceEdits = _editsOf(fix.site.unit);
    final arguments =
        fix.site.arguments ??
        (throw StateError('A call site the plan fixes passes arguments'));
    _requireImports(fix.site.unit, fallback.requiredElements);
    if (fix.replaced case final NamedArgument named) {
      final value = named.argumentExpression;
      sourceEdits.replace(value.offset, value.end, fallback.source);
      replacedNulls++;

      return;
    }
    if (fix.replaced case final Expression value) {
      sourceEdits.replace(value.offset, value.end, fallback.source);
      replacedNulls++;

      return;
    }

    (_appended[arguments] ??= (unit: fix.site.unit, texts: [])).texts.add(
      '${candidate.name}: ${fallback.source}',
    );
    inserted++;
  }

  void _appendArguments() {
    for (final MapEntry(key: arguments, value: (:unit, :texts))
        in _appended.entries) {
      final appended = texts.join(', ');
      final last = arguments.arguments.lastOrNull;
      final text = switch (last?.endToken.next?.lexeme) {
        _ when last == null => appended,
        ',' => '$appended,',
        _ => ', $appended',
      };
      _editsOf(unit).insert(arguments.rightParenthesis.offset, text);
    }
  }

  void _requireImports(ResolvedUnitResult unit, Iterable<Element> elements) {
    final scope = unit.unit.declaredFragment?.scope;
    final libraryPath = unit.libraryElement.firstFragment.source.fullName;
    for (final element in elements) {
      final name = element.name;
      final library = element.library;
      if (name == null ||
          library == null ||
          scope?.lookup(name).getter != null) {
        continue;
      }

      (_imports[libraryPath] ??= {}).add('${library.uri}');
    }
  }

  void _rebuildInitializers(ConstructorDeclaration constructor) {
    final initializers = constructor.initializers;
    final removed = initializers.where(_removedInitializers.contains).toList();
    if (removed.isEmpty) return;

    final sourceEdits = _editsOf(_unitOf(constructor));
    _requireOnlySeparatorsBetween(sourceEdits.source, initializers);
    final kept = [
      for (final initializer in initializers)
        if (!removed.contains(initializer))
          sourceEdits.renderAndConsume(initializer.offset, initializer.end),
    ];
    if (kept.isEmpty) {
      sourceEdits.replace(
        constructor.parameters.end,
        initializers.last.end,
        '',
      );
    } else {
      sourceEdits.replace(
        initializers.first.offset,
        initializers.last.end,
        kept.join(', '),
      );
    }
  }

  void _reorderNamedParameters(ConstructorDeclaration constructor) {
    final named = constructor.parameters.parameters
        .where((parameter) => parameter.isNamed)
        .toList();
    final ranks = [for (final parameter in named) _rankOf(parameter)];
    final isOrdered = [
      for (int index = 1; index < ranks.length; index++)
        ranks[index - 1] <= ranks[index],
    ].every((ordered) => ordered);
    if (isOrdered) return;

    final sourceEdits = _editsOf(_unitOf(constructor));
    _requireOnlySeparatorsBetween(sourceEdits.source, named);
    final rendered = [
      for (final (index, parameter) in named.indexed)
        (
          rank: ranks[index],
          text: sourceEdits.renderAndConsume(parameter.offset, parameter.end),
        ),
    ]..sort((a, b) => a.rank.compareTo(b.rank));
    sourceEdits.replace(
      named.first.offset,
      named.last.end,
      rendered.map((parameter) => parameter.text).join(', '),
    );
  }

  int _rankOf(FormalParameter parameter) {
    final isRequired = _isRequiredOnceHoisted(parameter);
    final category = switch (parameter) {
      SuperFormalParameter() when isRequired => 'required_super',
      _ when isRequired => 'required',
      FormalParameter(defaultClause: _?) => 'default',
      SuperFormalParameter() => 'super',
      _ => 'nullable',
    };

    return _namedOrder.indexOf(category);
  }

  bool _isRequiredOnceHoisted(FormalParameter parameter) =>
      parameter.isRequiredNamed ||
      _hoistedKeys.contains(
        HoistCandidate.parameterKeyOf(parameter.declaredFragment?.element),
      );

  void _requireOnlySeparatorsBetween(String source, List<AstNode> nodes) {
    for (int index = 1; index < nodes.length; index++) {
      final gap = source.substring(nodes[index - 1].end, nodes[index].offset);
      if (gap.replaceAll(',', '').trim().isNotEmpty) {
        throw StateError('Comment between ${nodes[index - 1]} and its next');
      }
    }
  }

  ResolvedUnitResult _unitOf(ConstructorDeclaration constructor) => _plan
      .hoisted
      .firstWhere((candidate) => candidate.constructor == constructor)
      .unit;

  void _addImports() {
    for (final MapEntry(key: path, value: uris) in _imports.entries) {
      final unit =
          _libraries[path] ?? (throw StateError('No library at $path'));
      final directives = unit.unit.directives;
      final offset = directives.isEmpty ? 0 : directives.last.end;
      final lines = [for (final uri in uris) "import '$uri';"];
      _editsOf(unit).insert(offset, '\n${lines.join('\n')}\n');
      importsAdded += lines.length;
    }
  }
}
