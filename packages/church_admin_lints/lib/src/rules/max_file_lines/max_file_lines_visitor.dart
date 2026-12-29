import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:church_admin_lints/src/rule_base/house_rule.dart';

class MaxFileLinesVisitor extends SimpleAstVisitor<void> {
  final HouseRule _rule;
  final int maxLines;

  MaxFileLinesVisitor(this._rule, {required this.maxLines});

  @override
  void visitCompilationUnit(CompilationUnit node) {
    final end = node.lineInfo.getLocation(node.endToken.end);
    final lines = end.columnNumber == 1 ? end.lineNumber - 1 : end.lineNumber;
    if (lines <= maxLines) return;

    _rule.reportAtOffset(
      node.beginToken.offset,
      node.beginToken.length,
      arguments: [maxLines],
    );
  }
}
