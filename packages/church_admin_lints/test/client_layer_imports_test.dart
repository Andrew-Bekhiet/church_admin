// test_reflective_loader only runs methods whose names start with test_.
// ignore_for_file: non_constant_identifier_names

import 'package:church_admin_lints/src/config/lint_options_loader.dart';
import 'package:church_admin_lints/src/rule_base/house_rule.dart';
import 'package:church_admin_lints/src/rules/layer_imports/layer_imports_rule.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'support/client_settings.dart';
import 'support/house_rule_test_base.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(ClientLayerImportsTest);
  });
}

@reflectiveTest
class ClientLayerImportsTest extends HouseRuleTestBase {
  @override
  String get ruleSettings => ClientSettings.of('layer_imports');

  @override
  HouseRule createRule(LintOptionsLoader optionsLoader) =>
      LayerImportsRule(optionsLoader: optionsLoader);

  @override
  void setUp() {
    for (final vendor in const [
      'flutter_bloc',
      'posthog_flutter',
      'sentry_flutter',
    ]) {
      newPackage(
        vendor,
      ).addFile('lib/$vendor.dart', 'class Imported {}\n');
    }
    super.setUp();
  }

  Future<void> test_applicationImportingPresentation() => _assertMayNotImport(
    importer: 'features/places/application/area_cubit.dart',
    imported: 'features/places/presentation/widgets/area_tile.dart',
  );

  Future<void> test_dataImportingPresentation() => _assertMayNotImport(
    importer: 'features/places/data/area_repository.dart',
    imported: 'features/places/presentation/widgets/area_tile.dart',
  );

  Future<void> test_domainOfCoreImportingPresentation() => _assertMayNotImport(
    importer: 'core/analytics/domain/models/analytics_event.dart',
    imported: 'features/entity_kit/presentation/widgets/entity_list.dart',
  );

  Future<void> test_presentationImportingPresentation() => _assertMayImport(
    importer: 'features/places/presentation/screens/area_screen.dart',
    imported: 'features/places/presentation/widgets/area_tile.dart',
  );

  Future<void> test_presentationReadingGeneratedGraphQL() =>
      _assertMayNotImport(
        importer: 'features/places/presentation/screens/area_screen.dart',
        imported: 'core/graphql/__generated__/schema.graphql.dart',
      );

  Future<void> test_utilsReadingGeneratedGraphQL() => _assertMayNotImport(
    importer: 'features/places/utils/address_inputs.dart',
    imported: 'core/graphql/__generated__/schema.graphql.dart',
  );

  Future<void> test_aFeatureImportingTheApp() => _assertMayNotImport(
    importer: 'features/places/application/area_cubit.dart',
    imported: 'app/church_admin_app.dart',
  );

  Future<void> test_aFeatureReachingAFolderBesideTheFeatures() =>
      _assertMayNotImport(
        importer: 'features/places/application/area_cubit.dart',
        imported: 'shared/shared_home.dart',
      );

  Future<void> test_aFeatureBuildingOnHome() => _assertMayNotImport(
    importer: 'features/places/application/area_cubit.dart',
    imported: 'features/home/application/home_cubit.dart',
  );

  Future<void> test_homeUsingItself() => _assertMayImport(
    importer: 'features/home/presentation/screens/home_screen.dart',
    imported: 'features/home/application/home_cubit.dart',
  );

  Future<void> test_domainKnowingABloc() => _assertMayNotUse(
    importer: 'features/places/domain/models/area.dart',
    vendor: 'flutter_bloc',
  );

  Future<void> test_aFeatureReachingAVendorOfTelemetry() async {
    await _assertMayNotUse(
      importer: 'features/places/application/area_tracker.dart',
      vendor: 'posthog_flutter',
    );
    await _assertMayNotUse(
      importer: 'features/places/application/area_reporter.dart',
      vendor: 'sentry_flutter',
    );
  }

  Future<void> test_telemetryDataReachingItsVendors() async {
    await _assertMayUse(
      importer: 'features/analytics/data/repos/analytics_sender.dart',
      vendor: 'posthog_flutter',
    );
    await _assertMayUse(
      importer: 'features/logging/data/repos/log_sender.dart',
      vendor: 'sentry_flutter',
    );
  }

  Future<void> test_aTelemetryServiceReachingItsProviders() =>
      _assertMayNotImport(
        importer: 'core/logging/application/services/logging_service.dart',
        imported: 'features/logging/data/repos/log_sender.dart',
      );

  Future<void> test_materialOfFlutter() => assertLintAtFileStart(
    'lib/src/features/places/presentation/widgets/area_tile.dart',
    """
import 'package:flutter/material.dart';
Widget? tile;
""",
    "import 'package:flutter/material.dart';",
    messageContainsAll: ['material comes from material_ui'],
  );

  Future<void> _assertMayNotImport({
    required String importer,
    required String imported,
  }) => _assertRefused(importer, _directiveFor(imported));

  Future<void> _assertMayImport({
    required String importer,
    required String imported,
  }) => _assertAccepted(importer, _directiveFor(imported));

  Future<void> _assertMayNotUse({
    required String importer,
    required String vendor,
  }) => _assertRefused(importer, "import 'package:$vendor/$vendor.dart';");

  Future<void> _assertMayUse({
    required String importer,
    required String vendor,
  }) => _assertAccepted(importer, "import 'package:$vendor/$vendor.dart';");

  Future<void> _assertRefused(String importer, String directive) =>
      assertLintAtFileStart(
        'lib/src/$importer',
        _importing(directive),
        directive,
      );

  Future<void> _assertAccepted(String importer, String directive) async {
    final file = newFile(
      '$testPackageRootPath/lib/src/$importer',
      _importing(directive),
    );
    await assertNoDiagnosticsInFile(file.path);
  }

  String _directiveFor(String imported) {
    newFile('$testPackageRootPath/lib/src/$imported', 'class Imported {}\n');

    return "import 'package:test/src/$imported';";
  }

  String _importing(String directive) => '$directive\nImported? imported;\n';
}
