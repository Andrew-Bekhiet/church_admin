import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:church_admin_lints/src/config/rule_options.dart';
import 'package:church_admin_lints/src/rule_base/house_rule.dart';

class KnownSourceFoldersVisitor extends SimpleAstVisitor<void> {
  final HouseRule _rule;
  final RuleOptions _options;

  KnownSourceFoldersVisitor(this._rule, this._options);

  @override
  void visitCompilationUnit(CompilationUnit node) {
    final filePath = node.declaredFragment?.source.fullName;
    if (filePath == null || !_options.covers(filePath)) return;

    _rule.reportAtToken(
      node.beginToken,
      arguments: [_options.relativePathOf(filePath)],
    );
  }
}
