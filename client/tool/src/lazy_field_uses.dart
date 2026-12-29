import 'package:analyzer/dart/ast/ast.dart';

import 'field_uses.dart';

/// Whether a field of a State has a value by the time dispose runs, once it is
/// `late`: a ref can no longer give it one there.
abstract final class LazyFieldUses {
  static const runBeforeDispose = {'initState', 'build'};

  static bool mayFirstBeReadByDispose(VariableDeclarationList fields) =>
      _usesOf(fields).any((uses) => uses.inDispose && !uses.surelyBefore);

  static bool areSurelyReadBeforeDispose(VariableDeclarationList fields) =>
      _usesOf(fields).every((uses) => uses.surelyBefore);

  static Iterable<FieldUses> _usesOf(VariableDeclarationList fields) =>
      fields.variables.map((variable) {
        final uses = FieldUses(variable.declaredFragment?.element);
        fields.thisOrAncestorOfType<ClassDeclaration>()?.accept(uses);

        return uses;
      });
}
