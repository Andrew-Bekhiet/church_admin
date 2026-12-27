// test_reflective_loader only runs methods whose names start with test_.
// ignore_for_file: non_constant_identifier_names

import 'package:church_admin_lints/src/config/lint_options_loader.dart';
import 'package:church_admin_lints/src/rule_base/house_rule.dart';
import 'package:church_admin_lints/src/rules/prefer_bloc_test/prefer_bloc_test_rule.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'support/house_rule_test_base.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(PreferBlocTestTest);
  });
}

@reflectiveTest
class PreferBlocTestTest extends HouseRuleTestBase {
  static const _cubit = '''
class CounterCubit extends Cubit<int> {
  CounterCubit() : super(0);
}
''';

  @override
  void setUp() {
    newPackage('bloc').addFile('lib/bloc.dart', '''
abstract class BlocBase<State> {
  BlocBase(State state);
}
abstract class Cubit<State> extends BlocBase<State> {
  Cubit(super.state);
}
''');
    newPackage('bloc_test').addFile('lib/bloc_test.dart', '''
void blocTest<B, S>(String description, {required B Function() build}) {}
''');
    newPackage('mocktail').addFile('lib/mocktail.dart', '''
class Mock {}
''');
    newPackage('test_api').addFile('lib/test_api.dart', '''
void test(Object? description, dynamic Function() body) {}
''');
    super.setUp();
  }

  @override
  HouseRule createRule(LintOptionsLoader optionsLoader) =>
      PreferBlocTestRule(optionsLoader: optionsLoader);

  Future<void> test_cubitBuiltInPlainTest() async {
    const content =
        '''
import 'package:bloc/bloc.dart';
import 'package:test_api/test_api.dart';
$_cubit
void main() {
  test('counts', () {
    final cubit = CounterCubit();
    return cubit;
  });
}
''';
    await assertDiagnostics(content, [
      lint(content.indexOf('CounterCubit();'), 'CounterCubit'.length),
    ]);
  }

  Future<void> test_cubitBuiltInBlocTest() => assertNoDiagnostics('''
import 'package:bloc/bloc.dart';
import 'package:bloc_test/bloc_test.dart';
$_cubit
void main() {
  blocTest<CounterCubit, int>('counts', build: () => CounterCubit());
}
''');

  Future<void> test_mockCubitBuiltInPlainTest() => assertNoDiagnostics('''
import 'package:bloc/bloc.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test_api/test_api.dart';
$_cubit
class MockCounterCubit extends Mock implements CounterCubit {}
void main() {
  test('stands in as a collaborator', () {
    final cubit = MockCounterCubit();
    return cubit;
  });
}
''');
}
