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

  Future<void> test_privateField() => assertDiagnosticsInRanges(
    '''
class Docs {
  [!/// Holds the hidden count.!]
  final int _hidden = 0;
  int get hidden => _hidden;
}
''',
    messageContainsAll: ['carry no doc comment'],
  );

  Future<void> test_privateConstructor() => assertDiagnosticsInRanges('''
class Docs {
  static final Object empty = Docs._empty();

  [!/// Builds an empty one.!]
  Docs._empty();
}
''');

  Future<void> test_privateClass() => assertDiagnosticsInRanges('''
[!/// A private class.!]
class _Private {}
final Object instance = _Private();
''');

  Future<void> test_plainCommentOnAPrivateMember() => assertNoDiagnostics('''
class Docs {
  // A plain comment may say why.
  final int _retries = 3;
  int get retries => _retries;
}
''');

  Future<void> test_publicMember() => assertNoDiagnostics('''
/// A public class.
class Docs {
  /// A public field.
  final int count = 0;
}
''');
}
