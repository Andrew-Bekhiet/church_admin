// test_reflective_loader only runs methods whose names start with test_.
// ignore_for_file: non_constant_identifier_names

import 'package:church_admin_lints/src/config/lint_options_loader.dart';
import 'package:church_admin_lints/src/rule_base/house_rule.dart';
import 'package:church_admin_lints/src/rules/layer_imports/layer_imports_rule.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'support/house_rule_test_base.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(LayerImportsTest);
  });
}

@reflectiveTest
class LayerImportsTest extends HouseRuleTestBase {
  @override
  String get ruleSettings => '''

    rules:
      - name: core does not depend on features
        from: lib/src/core/**
        except_from: lib/src/core/router.dart
        must_not_import:
          - lib/src/features/**
      - name: domain is independent
        from: lib/src/features/*/domain/**
        must_not_import:
          - lib/src/**/application/**
          - package:flutter/{material,widgets}.dart
      - name: features stay apart
        from: lib/src/features/<feature>/**
        must_not_import:
          - lib/src/features/*/data/**
        except:
          - lib/src/features/<feature>/**
          - lib/src/features/kit/data/**
      - name: only data folders use the kit
        from: lib/src/**
        except_from:
          - lib/src/features/*/data/**
          - lib/src/features/kit/**
        must_not_import: lib/src/features/kit/data/**
''';

  @override
  HouseRule createRule(LintOptionsLoader optionsLoader) =>
      LayerImportsRule(optionsLoader: optionsLoader);

  @override
  void setUp() {
    super.setUp();
    newFile('$testPackageRootPath/lib/src/features/alpha/domain/model.dart', '''
class Model {}
''');
    newFile('$testPackageRootPath/lib/src/features/alpha/data/repo.dart', '''
class Repo {}
''');
    newFile('$testPackageRootPath/lib/src/features/kit/data/lists.dart', '''
class Lists {}
''');
    newFile(
      '$testPackageRootPath/lib/src/features/alpha/application/cubit.dart',
      '''
class Cubit {}
''',
    );
  }

  Future<void> test_coreImportingAFeatureByPackageUri() =>
      assertLintAtFileStart(
        'lib/src/core/reader.dart',
        """
import 'package:test/src/features/alpha/domain/model.dart';
Model? model;
""",
        "import 'package:test/src/features/alpha/domain/model.dart';",
        messageContainsAll: [
          'core does not depend',
          "'package:test/src/features/alpha/domain/model.dart' matches",
        ],
      );

  Future<void> test_coreExportingAFeature() => assertLintAtFileStart(
    'lib/src/core/barrel.dart',
    """
export 'package:test/src/features/alpha/domain/model.dart';
""",
    "export 'package:test/src/features/alpha/domain/model.dart';",
    messageContainsAll: ['core does not depend'],
  );

  Future<void> test_importerListedInExceptFromIsNotReported() async {
    final file = newFile('$testPackageRootPath/lib/src/core/router.dart', """
import 'package:test/src/features/alpha/domain/model.dart';
Model? model;
""");
    await assertNoDiagnosticsInFile(file.path);
  }

  Future<void> test_domainImportingApplicationByRelativePath() =>
      assertLintAtFileStart(
        'lib/src/features/alpha/domain/uses_cubit.dart',
        """
import '../application/cubit.dart';
Cubit? cubit;
""",
        "import '../application/cubit.dart';",
        messageContainsAll: ['domain is independent'],
      );

  Future<void> test_domainImportingFlutterWidgets() => assertLintAtFileStart(
    'lib/src/features/alpha/domain/uses_widgets.dart',
    """
import 'package:flutter/widgets.dart';
Widget? widget;
""",
    "import 'package:flutter/widgets.dart';",
    messageContainsAll: ['domain is independent'],
  );

  Future<void> test_featureImportingAnotherFeaturesData() =>
      assertLintAtFileStart(
        'lib/src/features/beta/application/reader.dart',
        """
import 'package:test/src/features/alpha/data/repo.dart';
Repo? repo;
""",
        "import 'package:test/src/features/alpha/data/repo.dart';",
        messageContainsAll: ['features stay apart'],
      );

  Future<void> test_dataFolderImportingTheSharedKit() async {
    final file = newFile(
      '$testPackageRootPath/lib/src/features/beta/data/beta_repo.dart',
      """
import 'package:test/src/features/kit/data/lists.dart';
Lists? lists;
""",
    );
    await assertNoDiagnosticsInFile(file.path);
  }

  Future<void> test_applicationImportingTheSharedKit() => assertLintAtFileStart(
    'lib/src/features/beta/application/beta_cubit.dart',
    """
import 'package:test/src/features/kit/data/lists.dart';
Lists? lists;
""",
    "import 'package:test/src/features/kit/data/lists.dart';",
    messageContainsAll: ['only data folders use the kit'],
  );

  Future<void> test_featureImportingItsOwnData() async {
    final file = newFile(
      '$testPackageRootPath/lib/src/features/alpha/application/reader.dart',
      """
import 'package:test/src/features/alpha/data/repo.dart';
Repo? repo;
""",
    );
    await assertNoDiagnosticsInFile(file.path);
  }
}
