// test_reflective_loader only runs methods whose names start with test_.
// ignore_for_file: non_constant_identifier_names

import 'package:church_admin_lints/src/config/lint_options_loader.dart';
import 'package:church_admin_lints/src/rule_base/house_rule.dart';
import 'package:church_admin_lints/src/rules/avoid_service_locator/avoid_service_locator_rule.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'support/client_settings.dart';
import 'support/house_rule_test_base.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(ClientAvoidServiceLocatorTest);
  });
}

@reflectiveTest
class ClientAvoidServiceLocatorTest extends HouseRuleTestBase {
  static const _container = 'globalProviderContainer';
  static const _notificationCallbacks =
      'lib/src/features/notifications/application/'
      'notifications_service_callbacks.dart';

  @override
  String get ruleSettings => ClientSettings.of('avoid_service_locator');

  @override
  HouseRule createRule(LintOptionsLoader optionsLoader) =>
      AvoidServiceLocatorRule(optionsLoader: optionsLoader);

  @override
  void setUp() {
    super.setUp();
    newFile('$testPackageRootPath/lib/src/core/providers.dart', '''
Object $_container = Object();
class LoggingService {
  static Object get I => $_container;
}
''');
  }

  Future<void> test_aScreenReadingTheLog() => _assertMayRead(
    'lib/src/features/places/presentation/screens/area_screen.dart',
    'LoggingService.I',
  );

  Future<void> test_aCubitReadingTheLog() => _assertMayNotRead(
    'lib/src/features/places/application/area_cubit.dart',
    'LoggingService.I',
  );

  Future<void> test_aTestReadingTheLog() => _assertMayNotRead(
    'test/src/features/places/application/area_cubit_test.dart',
    'LoggingService.I',
  );

  Future<void> test_aScreenReadingTheContainer() => _assertMayNotRead(
    'lib/src/features/places/presentation/screens/area_screen.dart',
    _container,
  );

  Future<void> test_aJourneyReadingTheContainer() => _assertMayNotRead(
    'patrol_test/create_person_journey_test.dart',
    _container,
  );

  Future<void> test_theFilesThatNeedTheContainer() async {
    for (final path in const [
      'lib/main.dart',
      _notificationCallbacks,
      'test/src/test_provider_scope.dart',
      'patrol_test/support/running_app.dart',
    ]) {
      await _assertMayRead(path, _container);
    }
  }

  Future<void> _assertMayRead(String path, String access) async {
    final file = newFile('$testPackageRootPath/$path', _reading(access));
    await assertNoDiagnosticsInFile(file.path);
  }

  Future<void> _assertMayNotRead(String path, String access) =>
      assertDiagnosticsInRangesOfFile(path, _reading('[!$access!]'));

  String _reading(String access) =>
      "import 'package:test/src/core/providers.dart';\n"
      'Object find() => $access;\n';
}
