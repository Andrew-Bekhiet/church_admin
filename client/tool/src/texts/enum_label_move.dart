import 'package:analyzer/dart/ast/ast.dart';
import 'package:collection/collection.dart';

import 'arabic_literal.dart';
import 'enum_labels_read_in_presentation.dart';
import 'label_read.dart';
import 'source_edits.dart';
import 'text_index.dart';

/// Takes a text that every value of an enum passes to its constructor out of the
/// enum. When only presentation reads it, the field goes and the readers ask the
/// texts themselves; otherwise a getter that asks the texts takes its place.
class EnumLabelMove {
  static bool _isRemovable(ConstructorDeclaration constructor, int removed) =>
      constructor.parameters.parameters.length == removed &&
      constructor.initializers.isEmpty &&
      constructor.name == null &&
      constructor.body is EmptyFunctionBody;

  final EnumDeclaration _enum;
  final TextIndex _index;
  final SourceEdits _edits;
  final String _source;

  ConstructorDeclaration? get _constructor =>
      _enum.body.members.whereType<ConstructorDeclaration>().singleOrNull;

  Map<EnumField, EnumTexts> get textsByField => {
    for (final MapEntry(key: parameter, value: texts)
        in _movableParameters().entries)
      _fieldOf(parameter): texts,
  };

  Set<EnumField> get overriddenFields => {
    for (final field in _enum.body.members.whereType<FieldDeclaration>())
      if (field.metadata.any(
        (annotation) => annotation.name.name == 'override',
      ))
        (
          enumName: _enum.namePart.typeName.lexeme,
          field: field.fields.variables.first.name.lexeme,
        ),
  };

  EnumLabelMove(this._enum, this._index, this._edits, this._source);

  EnumField _fieldOf(FormalParameter parameter) => (
    enumName: _enum.namePart.typeName.lexeme,
    field: parameter.name?.lexeme ?? '',
  );

  /// Edits the enum and returns the literals that are gone.
  Set<StringLiteral> move(EnumLabelsReadInPresentation labels) {
    final constructor = _constructor;
    final moved = _movableParameters();
    if (constructor == null || moved.isEmpty) return const {};

    final arguments = {
      for (final parameter in moved.keys)
        ...?_argumentsFor(
          parameter,
          constructor.parameters.parameters,
        )?.values,
    };
    _removeArguments(arguments);
    _removeFieldsAndAddGetters(constructor, moved, labels);

    return {
      for (final argument in arguments)
        ...ArabicLiteral.allIn(argument).map((literal) => literal.node),
    };
  }

  Map<FieldFormalParameter, EnumTexts> _movableParameters() {
    final parameters =
        _constructor?.parameters.parameters ?? const <FormalParameter>[];

    return {
      for (final parameter in parameters.whereType<FieldFormalParameter>())
        if (_argumentsFor(parameter, parameters) case final passed?)
          if (_textsPassedAs(passed) case final texts?) parameter: texts,
    };
  }

  Map<String, Argument>? _argumentsFor(
    FieldFormalParameter parameter,
    List<FormalParameter> parameters,
  ) {
    final name = parameter.name.lexeme;
    final position = parameters
        .where((parameter) => parameter.isPositional)
        .toList()
        .indexOf(parameter);
    final passed = <String, Argument>{};
    for (final constant in _enum.body.constants) {
      final arguments =
          constant.arguments?.argumentList.arguments ?? const <Argument>[];
      final argument = parameter.isNamed
          ? arguments.whereType<NamedArgument>().firstWhereOrNull(
              (argument) => argument.name.lexeme == name,
            )
          : arguments
                .where((a) => a is! NamedArgument)
                .elementAtOrNull(
                  position,
                );
      if (argument == null) return null;
      passed[constant.name.lexeme] = argument;
    }

    return passed;
  }

  EnumTexts? _textsPassedAs(
    Map<String, Argument> passed,
  ) => _index.enumTexts.firstWhereOrNull(
    (texts) =>
        texts.enumName == _enum.namePart.typeName.lexeme &&
        const MapEquality<String, String?>().equals(texts.templates, {
          for (final MapEntry(key: value, value: argument) in passed.entries)
            value: switch (argument) {
              NamedArgument(:final StringLiteral argumentExpression) =>
                ArabicLiteral(argumentExpression).template,
              final StringLiteral literal => ArabicLiteral(literal).template,
              _ => null,
            },
        }),
  );

  void _removeArguments(Set<Argument> removed) {
    for (final constant in _enum.body.constants) {
      final list = constant.arguments;
      if (list == null) continue;
      final kept = list.argumentList.arguments.whereNot(removed.contains);
      if (kept.length == list.argumentList.arguments.length) continue;

      _edits.replaceNode(
        list,
        kept.isEmpty ? '' : '(${kept.map(_sourceOf).join(', ')})',
      );
    }
  }

  void _removeFieldsAndAddGetters(
    ConstructorDeclaration constructor,
    Map<FormalParameter, EnumTexts> moved,
    EnumLabelsReadInPresentation labels,
  ) {
    final names = {
      for (final parameter in moved.keys) parameter.name?.lexeme ?? '',
    };
    final overridden = <String>{};
    for (final field in _enum.body.members.whereType<FieldDeclaration>()) {
      final name = field.fields.variables.first.name.lexeme;
      if (!names.contains(name)) continue;
      if (field.metadata.isNotEmpty) overridden.add(name);
      _edits.replaceNode(field, '');
    }

    final getters = [
      for (final MapEntry(key: parameter, value: texts) in moved.entries)
        if (labels.textsOf(_fieldOf(parameter)) == null)
          if (parameter.name?.lexeme case final name?)
            [
              if (overridden.contains(name)) '@override',
              'String get $name => t.${texts.path}(${texts.parameter}: this);',
            ].join('\n'),
    ].join('\n\n');
    final firstGetter = _enum.body.members
        .whereType<MethodDeclaration>()
        .firstWhereOrNull((method) => method.isGetter && !method.isStatic);
    final isBehindGetter =
        firstGetter != null && firstGetter.offset < constructor.offset;
    if (getters.isNotEmpty) {
      _edits.insert(
        isBehindGetter ? firstGetter.offset : constructor.offset,
        '$getters\n\n',
      );
    }

    if (_isRemovable(constructor, moved.length)) {
      _edits.replaceNode(constructor, '');

      return;
    }
    final kept = constructor.parameters.parameters
        .whereNot(moved.keys.contains)
        .toList();
    final positional = kept.where((parameter) => parameter.isPositional);
    final named = kept.where((parameter) => parameter.isNamed);
    _edits.replaceNode(
      constructor.parameters,
      '(${[
        ...positional.map(_sourceOf),
        if (named.isNotEmpty) '{${named.map(_sourceOf).join(', ')}}',
      ].join(', ')})',
    );
  }

  String _sourceOf(AstNode node) => _source.substring(node.offset, node.end);
}
