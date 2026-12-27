// test_reflective_loader only runs methods whose names start with test_.
// ignore_for_file: non_constant_identifier_names

import 'package:church_admin_lints/src/config/lint_options_loader.dart';
import 'package:church_admin_lints/src/rule_base/house_rule.dart';
import 'package:church_admin_lints/src/rules/dispose_returns_void/dispose_returns_void_rule.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'support/house_rule_test_base.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(DisposeReturnsVoidTest);
  });
}

@reflectiveTest
class DisposeReturnsVoidTest extends HouseRuleTestBase {
  @override
  HouseRule createRule(LintOptionsLoader optionsLoader) =>
      DisposeReturnsVoidRule(optionsLoader: optionsLoader);

  Future<void> test_asyncDisposeOverridingVoidSuperclassDispose() =>
      assertLintAt(
        '''
class Notifier extends Disposable {
  @override
  Future<void> dispose() async {
    super.dispose();
  }
}

class Disposable {
  void dispose() {}
}
''',
        'dispose',
        messageContainsAll: ['overrides a void dispose()'],
      );

  Future<void> test_asyncDisposeOverridingVoidMixinDispose() => assertLintAt(
    '''
class Notifier with Disposable {
  @override
  Future<void> dispose() async {
    super.dispose();
  }
}

mixin Disposable {
  void dispose() {}
}
''',
    'dispose',
  );

  Future<void> test_asyncDisposeOverridingState() => assertLintAt(
    '''
import 'package:flutter/widgets.dart';

class Screen extends StatefulWidget {
  const Screen({super.key});

  @override
  State<Screen> createState() => _ScreenState();
}

class _ScreenState extends State<Screen> {
  @override
  Widget build(BuildContext context) => const SizedBox();

  @override
  Future<void> dispose() async {
    super.dispose();
  }
}
''',
    'dispose',
  );

  Future<void> test_futureDisposeImplementingVoidInterface() => assertLintAt(
    '''
class Controller implements Disposable {
  @override
  Future<void> dispose() => Future.value();
}

abstract interface class Disposable {
  void dispose();
}
''',
    'dispose',
  );

  Future<void> test_voidDisposeOverridingState() => assertNoDiagnostics('''
import 'package:flutter/widgets.dart';

class Screen extends StatefulWidget {
  const Screen({super.key});

  @override
  State<Screen> createState() => _ScreenState();
}

class _ScreenState extends State<Screen> {
  @override
  Widget build(BuildContext context) => const SizedBox();

  @override
  void dispose() {
    super.dispose();
  }
}
''');

  Future<void> test_asyncDisposeOverridingNothing() => assertNoDiagnostics('''
class Service {
  Future<void> dispose() async {}
}
''');

  Future<void> test_asyncDisposeImplementingFutureInterface() =>
      assertNoDiagnostics('''
abstract interface class Repository {
  Future<void> dispose();
}

class RepositoryImpl implements Repository {
  @override
  Future<void> dispose() async {}
}
''');

  Future<void> test_asyncDisposeOverridingFutureDispose() =>
      assertNoDiagnostics('''
class Service {
  Future<void> dispose() async {}
}

class LoggedService extends Service {
  @override
  Future<void> dispose() async {}
}
''');
}
