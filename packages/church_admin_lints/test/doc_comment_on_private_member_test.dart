// test_reflective_loader only runs methods whose names start with test_.
// ignore_for_file: non_constant_identifier_names

import 'package:church_admin_lints/src/config/lint_options_loader.dart';
import 'package:church_admin_lints/src/rule_base/house_rule.dart';
import 'package:church_admin_lints/src/rules/doc_comment_on_private_member/doc_comment_on_private_member_rule.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'support/house_rule_test_base.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(DocCommentOnPrivateMemberTest);
  });
}

@reflectiveTest
class DocCommentOnPrivateMemberTest extends HouseRuleTestBase {
  @override
  HouseRule createRule(LintOptionsLoader optionsLoader) =>
      DocCommentOnPrivateMemberRule(optionsLoader: optionsLoader);

  Future<void> test_privateField() async {
    const comment = '/// Holds the hidden count.';
    const content =
        '''
class Docs {
  $comment
  final int _hidden = 0;
  int get hidden => _hidden;
}
''';
    await assertDiagnostics(content, [
      lint(content.indexOf(comment), comment.length),
    ]);
  }

  Future<void> test_privateClass() async {
    const comment = '/// A private class.';
    const content =
        '''
$comment
class _Private {}
final Object instance = _Private();
''';
    await assertDiagnostics(content, [lint(0, comment.length)]);
  }

  Future<void> test_publicMember() async {
    await assertNoDiagnostics('''
/// A public class.
class Docs {
  /// A public field.
  final int count = 0;
}
''');
  }
}
