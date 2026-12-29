import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:church_admin_lints/src/rule_base/house_rule.dart';

class AvoidPartDirectivesVisitor extends SimpleAstVisitor<void> {
  static final _generatedFile = RegExp(
    r'\.(g|gr|freezed|gql|graphql)\.dart$',
  );

  final HouseRule _rule;

  AvoidPartDirectivesVisitor(this._rule);

  @override
  void visitPartDirective(PartDirective node) {
    if (_generatedFile.hasMatch(node.uri.stringValue ?? '')) return;

    _rule.reportAtNode(node, arguments: ['part']);
  }

  @override
  void visitPartOfDirective(PartOfDirective node) {
    _rule.reportAtNode(node, arguments: ['part of']);
  }
}
