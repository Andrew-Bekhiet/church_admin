import 'package:analyzer/dart/ast/ast.dart';

import 'field_uses.dart';

/// Whether a `late` field of a State has a value by the time dispose runs: a ref
/// can no longer give it one there.
abstract final class LazyFieldUses {
  static const runBeforeDispose = {'initState', 'build'};

  static bool mayFirstBeReadByDispose(VariableDeclarationList fields) {
    final owner = fields.thisOrAncestorOfType<ClassDeclaration>();
    if (owner == null) return true;

    return fields.variables.any((variable) {
      final uses = FieldUses(variable.declaredFragment?.element);
      owner.accept(uses);

      return uses.inDispose && !uses.surelyBefore;
    });
  }
}
