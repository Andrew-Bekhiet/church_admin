import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:collection/collection.dart';

import 'locator_read.dart';
import 'ref_timing.dart';
import 'source_edits.dart';

/// The locals that hold a service for the reads that may run without a ref.
class RefLocals {
  final Map<FunctionBody, Map<String, LocatorRead>> _readsByBody = {};

  RefLocals(List<LocatorRead> reads) {
    final needed = [
      for (final read in reads)
        if (RefTiming.mayRunWithoutWidget(read.access))
          if (RefTiming.bodyForLocal(read.access) case final body?)
            (body, read),
    ]..sort((a, b) => a.$1.offset.compareTo(b.$1.offset));
    for (final (body, read) in needed) {
      if (covers(read)) continue;

      (_readsByBody[body] ??= {})[read.provider] = read;
    }
  }

  bool covers(LocatorRead read) => _readsByBody.entries.any(
    (entry) =>
        entry.value.containsKey(read.provider) &&
        entry.key.offset <= read.access.offset &&
        read.access.end <= entry.key.end,
  );

  void declareIn(SourceEdits source) {
    final innermostFirst = _readsByBody.entries.sorted(
      (a, b) => b.key.offset.compareTo(a.key.offset),
    );
    for (final MapEntry(key: body, value: reads) in innermostFirst) {
      final declarations = [
        for (final read in reads.values) read.localDeclaration,
      ].join('\n');
      switch (body) {
        case BlockFunctionBody(:final block):
          _declareAtStartOf(block, declarations, source);

        case final ExpressionFunctionBody expressionBody:
          _turnIntoBlock(expressionBody, declarations, source);

        case _:
          throw StateError('No body to declare $declarations in');
      }
    }
  }

  void _declareAtStartOf(Block block, String declarations, SourceEdits source) {
    final first = block.statements.firstOrNull;
    final startsWithSuper =
        first != null && first.toSource().startsWith('super.');
    source.insert(
      startsWithSuper ? first.end : block.leftBracket.end,
      '\n$declarations\n',
    );
  }

  void _turnIntoBlock(
    ExpressionFunctionBody body,
    String declarations,
    SourceEdits source,
  ) {
    final expression = body.expression;
    final value = source.renderAndConsume(expression.offset, expression.end);
    final statement = _returnsNothing(body) ? '$value;' : 'return $value;';
    source.replace(
      body.functionDefinition.offset,
      body.end,
      '{\n$declarations\n\n$statement\n}',
    );
  }

  bool _returnsNothing(ExpressionFunctionBody body) => switch (body.parent) {
    MethodDeclaration(:final declaredFragment?) =>
      declaredFragment.element.returnType is VoidType,
    _ => false,
  };
}
