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
  static ProviderContainer containerOf(Object context, {bool listen = true}) =>
      ProviderContainer();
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

  Future<void> test_aDefaultThatReadsAnAccessor() =>
      assertDiagnosticsInRangesOfFile(
        'lib/places/application/area_cubit.dart',
        '''
$_import
Object find(Geocoder? geocoder) => geocoder ?? [!Geocoder.I!];
''',
        messageContainsAll: ["'Geocoder.I'"],
      );

  Future<void> test_presentationReadingAnAccessorThatIsNotShared() =>
      assertDiagnosticsInRangesOfFile(
        'lib/places/presentation/area_screen.dart',
        '''
$_import
class AreaScreen {
  final Object geocoder = [!Geocoder.I!];
}
''',
      );

  Future<void> test_aReadOfTheGlobalContainer() =>
      assertDiagnosticsInRangesOfFile(
        'lib/places/presentation/area_screen.dart',
        '''
$_import
Object find() => [!globalProviderContainer!].read(Object);
''',
        messageContainsAll: ["'globalProviderContainer'"],
      );

  Future<void> test_aLookupOfTheScopesContainer() =>
      assertDiagnosticsInRangesOfFile(
        'lib/places/presentation/area_screen.dart',
        '''
$_import
Object find(Object context) => /*[0*/ProviderScope.containerOf/*0]*/(context);
Object read(Object context) =>
    /*[1*/ProviderScope.containerOf/*1]*/(context, listen: false).read(Object);
''',
        messageContainsAll: ["'ProviderScope.containerOf'"],
      );

  Future<void> test_aLookupOfTheScopesContainerInAnAllowedFile() =>
      assertDiagnosticsInRangesOfFile('lib/main.dart', '''
$_import
Object find(Object context) => [!ProviderScope.containerOf!](context);
''');

  Future<void> test_anAllowedFileReadsTheGlobalContainer() => _assertAccepted(
    'lib/main.dart',
    'Object find() => [globalProviderContainer.read(Object), Geocoder.I];',
  );

  Future<void> test_declaringAnAccessorThatIsNotShared() =>
      assertDiagnosticsInRangesOfFile('lib/launcher.dart', '''
$_import
class Launcher {
  static Object get I => [!globalProviderContainer!].read(Launcher);
}
''');

  Future<void> test_declaringASharedAccessor() => _assertAccepted(
    'lib/tracker.dart',
    'class Tracker {'
        ' static Object get I => globalProviderContainer.read(Tracker); }',
  );

  Future<void> test_presentationReadsASharedAccessor() => _assertAccepted(
    'lib/places/presentation/area_screen.dart',
    'Object find() => Tracker.I;',
  );

  Future<void> test_anotherLayerReadingASharedAccessor() =>
      assertDiagnosticsInRangesOfFile(
        'lib/places/application/area_cubit.dart',
        '''
$_import
class AreaCubit {
  final Object tracker;
  AreaCubit({Object? tracker}) : tracker = tracker ?? [!Tracker.I!];
}
''',
      );

  Future<void> test_anotherStaticMemberOfAClassWithAnAccessor() =>
      _assertAccepted(
        'lib/places/application/area_cubit.dart',
        'int find() => Geocoder.defaultZoom;',
      );

  Future<void> _assertAccepted(String path, String code) async {
    final file = newFile('$testPackageRootPath/$path', '$_import$code\n');
    await assertNoDiagnosticsInFile(file.path);
  }
}
