// test_reflective_loader only runs methods whose names start with test_.
// ignore_for_file: non_constant_identifier_names

import 'package:church_admin_lints/src/config/lint_options_loader.dart';
import 'package:church_admin_lints/src/rule_base/house_rule.dart';
import 'package:church_admin_lints/src/rules/known_source_folders/known_source_folders_rule.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'support/client_settings.dart';
import 'support/house_rule_test_base.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(KnownSourceFoldersTest);
  });
}

@reflectiveTest
class KnownSourceFoldersTest extends HouseRuleTestBase {
  @override
  String get ruleSettings => ClientSettings.of('known_source_folders');

  @override
  HouseRule createRule(LintOptionsLoader optionsLoader) =>
      KnownSourceFoldersRule(optionsLoader: optionsLoader);

  Future<void> test_aNewFolderOfAFeature() => assertDiagnosticsInRangesOfFile(
    'lib/src/features/places/helpers/area_helper.dart',
    '[!class!] AreaHelper {}\n',
    messageContainsAll: ['lib/src/features/places/helpers/area_helper.dart'],
  );

  Future<void> test_aNewFolderBesideTheFeatures() =>
      _assertUnknown('lib/src/shared/shared_home.dart');

  Future<void> test_aNewFolderBesideSrc() =>
      _assertUnknown('lib/shared/shared_home.dart');

  Future<void> test_aLooseFileOfAFeature() =>
      _assertUnknown('lib/src/features/places/area_saver.dart');

  Future<void> test_aPartInANewFolder() async {
    newFile('$testPackageRootPath/lib/src/app/router.dart', '''
part '../shared/home_route.dart';
''');
    await _assertUnknown(
      'lib/src/shared/home_route.dart',
      "[!part!] of '../app/router.dart';\n",
    );
  }

  Future<void> test_everyPlaceTheGuideNames() async {
    for (final path in [
      'lib/main.dart',
      'lib/src/app/church_admin_app.dart',
      'lib/src/core/utils/arabic_digits.dart',
      'lib/src/features/places/application/area_cubit.dart',
      'lib/src/features/places/data/area_repository.dart',
      'lib/src/features/places/domain/models/area.dart',
      'lib/src/features/places/presentation/screens/area_screen.dart',
      'lib/src/features/places/utils/area_inputs.dart',
      'test/anything/area_test.dart',
    ]) {
      final file = newFile('$testPackageRootPath/$path', 'class Area {}\n');
      await assertNoDiagnosticsInFile(file.path);
    }
  }

  Future<void> _assertUnknown(
    String path, [
    String markedContent = '[!class!] Loose {}\n',
  ]) => assertDiagnosticsInRangesOfFile(path, markedContent);
}
