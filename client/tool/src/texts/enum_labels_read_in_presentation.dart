import 'package:analyzer/dart/ast/ast.dart';
import 'package:collection/collection.dart';

import 'label_read.dart';
import 'text_index.dart';

/// The texts of the enum fields that only presentation reads, each through a
/// plain `value.field`: the field goes, and every reader asks the texts.
class EnumLabelsReadInPresentation {
  static const _presentation = '/presentation/';

  final Map<EnumField, EnumTexts> _textsByField;
  final Set<EnumField> _readElsewhere = {};

  List<EnumField> get fieldsKeptAsGetters => _textsByField.keys
      .where(_readElsewhere.contains)
      .sortedBy((key) => '${key.enumName}.${key.field}');

  EnumLabelsReadInPresentation(
    this._textsByField, {
    required Set<EnumField> overridden,
  }) {
    _readElsewhere.addAll(overridden);
  }

  void addReadsOf(CompilationUnit unit, {required String path}) {
    for (final read in LabelRead.allIn(unit)) {
      if (read.node == null || !path.contains(_presentation)) {
        _readElsewhere.add(read.field);
      }
    }
  }

  EnumTexts? textsOf(EnumField field) =>
      _readElsewhere.contains(field) ? null : _textsByField[field];

  bool mentionsAny(String source) => _textsByField.keys
      .map((key) => key.field)
      .toSet()
      .any((field) => RegExp('\\b$field\\b').hasMatch(source));
}
