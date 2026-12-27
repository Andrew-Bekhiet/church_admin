// test_reflective_loader only runs methods whose names start with test_.
// ignore_for_file: non_constant_identifier_names

import 'package:church_admin_lints/src/config/lint_options_loader.dart';
import 'package:church_admin_lints/src/rule_base/house_rule.dart';
import 'package:church_admin_lints/src/rules/avoid_service_locator/avoid_service_locator_rule.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'support/house_rule_test_base.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(AvoidServiceLocatorTest);
  });
}

@reflectiveTest
class AvoidServiceLocatorTest extends HouseRuleTestBase {
  static const _import = "import 'package:test/providers.dart';\n";

  @override
  String get ruleSettings => '''

    allowed:
      - lib/providers.dart
      - lib/main.dart
    shared_accessors:
      - Tracker
    shared_accessors_readable_in:
      - lib/*/presentation/**
''';

  @override
  HouseRule createRule(LintOptionsLoader optionsLoader) =>
      AvoidServiceLocatorRule(optionsLoader: optionsLoader);

  @override
  void setUp() {
    super.setUp();
    newFile('$testPackageRootPath/lib/providers.dart', '''
class ProviderContainer {
  T read<T>(Object provider) => provider as T;
}
class ProviderScope {
  static ProviderContainer containerOf(Object context) => ProviderContainer();
}
ProviderContainer globalProviderContainer = ProviderContainer();
class Geocoder {
  static const defaultZoom = 12;
  static Geocoder get I => globalProviderContainer.read(Geocoder);
}
class Tracker {
  static Tracker get I => globalProviderContainer.read(Tracker);
}
''');
  }

  Future<void> test_aDefaultThatReadsAnAccessor() => _assertReported(
    'lib/places/application/area_cubit.dart',
    'Object find(Geocoder? geocoder) => geocoder ?? Geocoder.I;',
    'Geocoder.I',
  );

  Future<void> test_aReadOfTheGlobalContainer() => _assertReported(
    'lib/places/presentation/area_screen.dart',
    'Object find() => globalProviderContainer.read(Object);',
    'globalProviderContainer',
  );

  Future<void> test_aLookupOfTheScopesContainer() => _assertReported(
    'lib/places/presentation/area_screen.dart',
    'Object find(Object context) => ProviderScope.containerOf(context);',
    'ProviderScope.containerOf',
  );

  Future<void> test_aLookupOfTheScopesContainerInAnAllowedFile() =>
      _assertReported(
        'lib/main.dart',
        'Object find(Object context) => ProviderScope.containerOf(context);',
        'ProviderScope.containerOf',
      );

  Future<void> test_anAllowedFileReadsTheGlobalContainer() => _assertAccepted(
    'lib/main.dart',
    'Object find() => [globalProviderContainer.read(Object), Geocoder.I];',
  );

  Future<void> test_declaringAnAccessorThatIsNotShared() => _assertReported(
    'lib/launcher.dart',
    'class Launcher {'
        ' static Object get I => globalProviderContainer.read(Launcher); }',
    'globalProviderContainer',
  );

  Future<void> test_declaringASharedAccessor() => _assertAccepted(
    'lib/tracker.dart',
    'class Tracker {'
        ' static Object get I => globalProviderContainer.read(Tracker); }',
  );

  Future<void> test_presentationReadsASharedAccessor() => _assertAccepted(
    'lib/places/presentation/area_screen.dart',
    'Object find() => Tracker.I;',
  );

  Future<void> test_anotherLayerReadingASharedAccessor() => _assertReported(
    'lib/places/application/area_cubit.dart',
    'Object find() => Tracker.I;',
    'Tracker.I',
  );

  Future<void> test_anotherStaticMemberOfAClassWithAnAccessor() =>
      _assertAccepted(
        'lib/places/application/area_cubit.dart',
        'int find() => Geocoder.defaultZoom;',
      );

  Future<void> _assertReported(String path, String code, String access) =>
      assertLintAtFileStart(
        path,
        '$_import$code\n',
        access,
        messageContainsAll: ["'$access'"],
      );

  Future<void> _assertAccepted(String path, String code) async {
    final file = newFile('$testPackageRootPath/$path', '$_import$code\n');
    await assertNoDiagnosticsInFile(file.path);
  }
}
