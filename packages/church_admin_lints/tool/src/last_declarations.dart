import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';

/// Moves each `dispose()` to the end of its class and each `WidgetKeys` class
/// to the end of its file.
class LastDeclarations {
  static bool _isDispose(ClassMember member) =>
      member is MethodDeclaration &&
      !member.isStatic &&
      member.name.lexeme == 'dispose';

  static bool _holdsWidgetKeys(CompilationUnitMember declaration) =>
      declaration is ClassDeclaration &&
      declaration.extendsClause?.superclass.name.lexeme == 'WidgetKeys';

  const LastDeclarations();

  String movedLastIn(String source) {
    String current = source;
    while (true) {
      final next = _withFirstMisplacedMovedLast(current);
      if (next == null) return current;
      current = next;
    }
  }

  String? _withFirstMisplacedMovedLast(String source) {
    final unit = parseString(content: source, throwIfDiagnostics: false).unit;
    for (final declaration in unit.declarations) {
      if (declaration is! ClassDeclaration) continue;
      final members = declaration.body.members;
      for (final member in members) {
        if (_isDispose(member) && member != members.last) {
          return _movedAfter(source, member, members.last);
        }
      }
    }
    final lastOther = unit.declarations.lastIndexWhere(
      (declaration) => !_holdsWidgetKeys(declaration),
    );
    for (final early in unit.declarations.take(lastOther + 1)) {
      if (_holdsWidgetKeys(early)) {
        return _movedAfter(source, early, unit.declarations.last);
      }
    }

    return null;
  }

  String _movedAfter(String source, Declaration moved, Declaration last) {
    final start = _lineStartOf(
      source,
      moved.beginToken.precedingComments?.offset ?? moved.offset,
    );
    final next = moved.endToken.next;
    final gapEnd = next == null
        ? moved.end
        : _lineStartOf(source, next.precedingComments?.offset ?? next.offset);

    return [
      source.substring(0, start),
      source.substring(gapEnd, last.end),
      '\n\n',
      source.substring(start, moved.end),
      source.substring(last.end),
    ].join();
  }

  int _lineStartOf(String source, int offset) =>
      source.substring(0, offset).lastIndexOf('\n') + 1;
}
