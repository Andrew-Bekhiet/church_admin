// test_reflective_loader only runs methods whose names start with test_.
// ignore_for_file: non_constant_identifier_names

import 'package:church_admin_lints/src/config/lint_options_loader.dart';
import 'package:church_admin_lints/src/rule_base/house_rule.dart';
import 'package:church_admin_lints/src/rules/avoid_verify_only_tests/avoid_verify_only_tests_rule.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'support/house_rule_test_base.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(AvoidVerifyOnlyTestsTest);
  });
}

@reflectiveTest
class AvoidVerifyOnlyTestsTest extends HouseRuleTestBase {
  static const _imports = '''
import 'package:mocktail/mocktail.dart';
import 'package:flutter_test/flutter_test.dart';
class Mock {
  @override
  Object? noSuchMethod(Invocation invocation) => null;
}
class Repository { void save(int id) {} }
class MockRepository extends Mock implements Repository {}
class Launcher { void open(Uri uri) {} }
class MockLauncher extends Mock implements Launcher {}
final repository = MockRepository();
final launcher = MockLauncher();
''';

  @override
  String get ruleSettings => '''

    edges: [Launcher]
''';

  @override
  void setUp() {
    newPackage('mocktail').addFile('lib/mocktail.dart', '''
class VerificationResult { void called(int times) {} }
typedef Verify = VerificationResult Function<T>(T Function() call);
Verify get verify => throw '';
Verify get verifyNever => throw '';
''');
    newPackage('flutter_test').addFile('lib/flutter_test.dart', '''
void test(String name, void Function() body) {}
void testWidgets(String name, Future<void> Function(Object) body) {}
void blocTest(String name, {Object? Function()? expect, Object? Function(Object)? verify}) {}
void expect(Object? actual, Object? matcher) {}
''');
    super.setUp();
  }

  @override
  HouseRule createRule(LintOptionsLoader optionsLoader) =>
      AvoidVerifyOnlyTestsRule(optionsLoader: optionsLoader);

  Future<void> _assertReported(String test, String place) => assertLintAt(
    '$_imports\nvoid main() {\n$test\n}\n',
    place,
    startingAfter: 'void main() {\n',
    messageContainsAll: ["'MockRepository'"],
  );

  Future<void> _assertFine(String test) =>
      assertNoDiagnostics('$_imports\nvoid main() {\n$test\n}\n');

  Future<void> test_testThatOnlyVerifies() => _assertReported('''
  test('saves', () {
    repository.save(1);
    verify(() => repository.save(1)).called(1);
  });
''', 'test');

  Future<void> test_testThatOnlyVerifiesNoCall() => _assertReported('''
  testWidgets('saves nothing', (tester) async {
    verifyNever(() => repository.save(1));
  });
''', 'testWidgets');

  Future<void> test_blocTestThatOnlyVerifies() => _assertReported('''
  blocTest('saves', verify: (_) => verify(() => repository.save(1)));
''', 'blocTest');

  Future<void> test_testThatAlsoExpects() => _assertFine('''
  test('saves', () {
    verify(() => repository.save(1));
    expect(1, 1);
  });
''');

  Future<void> test_testWithItsOwnExpectingHelper() => _assertFine('''
  void expectSaved() => expect(1, 1);
  test('saves', () {
    expectSaved();
    verify(() => repository.save(1));
  });
''');

  Future<void> test_blocTestThatExpectsStates() => _assertFine('''
  blocTest(
    'saves',
    expect: () => [1],
    verify: (_) => verify(() => repository.save(1)),
  );
''');

  Future<void> test_callAtTheEdgeOfTheApp() => _assertFine('''
  test('opens the page', () {
    verify(() => launcher.open(Uri()));
  });
''');
}
