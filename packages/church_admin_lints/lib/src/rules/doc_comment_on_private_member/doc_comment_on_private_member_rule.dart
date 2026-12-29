import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/error/error.dart';
import 'package:church_admin_lints/src/config/rule_options.dart';
import 'package:church_admin_lints/src/rule_base/house_rule.dart';
import 'package:church_admin_lints/src/rules/doc_comment_on_private_member/doc_comment_on_private_member_visitor.dart';
import 'package:church_admin_lints/src/rules/doc_comment_on_private_member/fixes/remove_doc_comment_fix.dart';

class DocCommentOnPrivateMemberRule extends HouseRule {
  static const lintCode = LintCode(
    'doc_comment_on_private_member',
    'Private declarations carry no doc comment.',
    correctionMessage:
        'Rename the declaration until the name says what the comment does, '
        'then remove the comment.',
  );

  @override
  List<FixGenerator> get fixes => const [RemoveDocCommentFix.new];

  DocCommentOnPrivateMemberRule({required super.optionsLoader})
    : super(code: lintCode);

  @override
  void registerVisitors(
    RuleVisitorRegistry registry,
    RuleContext context,
    RuleOptions options,
  ) {
    registry.addComment(this, DocCommentOnPrivateMemberVisitor(this));
  }
}
