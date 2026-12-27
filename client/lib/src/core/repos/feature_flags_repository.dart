import 'package:church_admin/src/core/logging/domain/models/logging_settings.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/advanced_search/application/advanced_queries_metadata.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:pub_semver/pub_semver.dart';

class FeatureFlagsRepository {
  static FeatureFlagsRepository get I =>
      globalProviderContainer.read(featureFlagsRepoProvider);

  static const Duration averageMonthDuration = Duration(days: 30);

  static const String latestVersionKey = 'latestVersion';
  static const String downloadPageURLKey = 'downloadPageURL';
  static const String releaseNotesURLKey = 'releaseNotesURL';
  static const String mustForceUpdateKey = 'mustForceUpdate';
  static const String forceUpdateMessageKey = 'forceUpdateMessage';
  static const String isUnderMaintenanceKey = 'isUnderMaintenance';
  static const String maintenanceMessageKey = 'maintenanceMessage';
  static const String disabledRoutesKey = 'disabledRoutes';
  static const String enableSentryKey = 'enableSentry';
  static const String enablePostHogLogsKey = 'enablePostHogLogs';
  static const String sessionReplaySampleRateKey = 'sessionReplaySampleRate';
  static const String allowAddingCustomObjectsKey = 'allowAddingCustomObjects';
  static const String enablePersonNationalIdKey = 'enablePersonNationalId';
  static const String enableAccountClaimingByEmailKey =
      'enableAccountClaimingByEmail';
  static const String enableDataChecksKey = 'enableDataChecks';
  static const String enableAnalyticsKey = 'enableAnalytics';
  static const String spiritualNotebookSupervisionKey =
      'spiritual_notebook_supervision';
  static const String spiritualNotebookBetaKey = 'spiritual_notebook_beta';
  static const String spiritualNotebookGroupRulesKey =
      'spiritual_notebook_group_rules';
  static const String spiritualNotebookRuleQuestionsKey =
      'spiritual_notebook_rule_questions';

  final FirebaseRemoteConfig _remoteConfig;
  final PackageInfo _packageInfo;

  Version get latestVersion =>
      Version.parse(_remoteConfig.getString(latestVersionKey));

  Uri get downloadUrl => Uri.parse(_remoteConfig.getString(downloadPageURLKey));

  Uri? get releaseNotesUrl {
    final rawValue = _remoteConfig.getString(releaseNotesURLKey);

    if (rawValue.isEmpty) {
      return null;
    }

    return Uri.parse(rawValue);
  }

  bool get mustForceUpdate => _remoteConfig.getBool(mustForceUpdateKey);

  bool get enablePersonNationalId =>
      _remoteConfig.getBool(enablePersonNationalIdKey);

  bool get enableAccountClaimingByEmail =>
      _remoteConfig.getBool(enableAccountClaimingByEmailKey);

  bool get enableDataChecks => _remoteConfig.getBool(enableDataChecksKey);

  bool get enableAnalytics => _remoteConfig.getBool(enableAnalyticsKey);

  /// Whether a servant follows his classes' notebooks. Off, the follow-up
  /// shows «قريبا» and asks the Core nothing.
  bool get enableSpiritualNotebookSupervision =>
      _remoteConfig.getBool(spiritualNotebookSupervisionKey);

  /// Whether a servant sets a rule for his whole class and the priest for a
  /// whole service. Off, no screen offers it.
  bool get enableSpiritualNotebookGroupRules =>
      _remoteConfig.getBool(spiritualNotebookGroupRulesKey);

  /// Off, no screen offers or shows reflection questions or own items.
  bool get enableSpiritualNotebookRuleQuestions =>
      _remoteConfig.getBool(spiritualNotebookRuleQuestionsKey);

  /// Whether the notebook still shows its «بيتا» chip.
  bool get isSpiritualNotebookBeta =>
      _remoteConfig.getBool(spiritualNotebookBetaKey);

  String? get forceUpdateMessage {
    final rawValue = _remoteConfig.getString(forceUpdateMessageKey);

    if (rawValue.isEmpty) {
      return null;
    }

    return rawValue;
  }

  bool get isUnderMaintenance => _remoteConfig.getBool(isUnderMaintenanceKey);

  String? get maintenanceMessage {
    final rawValue = _remoteConfig.getString(maintenanceMessageKey);

    if (rawValue.isEmpty) {
      return null;
    }

    return rawValue;
  }

  Set<String> get disabledRoutes {
    final rawValue = _remoteConfig.getString(disabledRoutesKey);

    if (rawValue.isEmpty) {
      return {};
    }

    return rawValue.split(',').toSet();
  }

  bool get enableSentry => _remoteConfig.getBool(enableSentryKey);

  bool get enablePostHogLogs => _remoteConfig.getBool(enablePostHogLogsKey);

  double get sessionReplaySampleRate =>
      _remoteConfig.getDouble(sessionReplaySampleRateKey);

  LoggingSettings get loggingSettings => LoggingSettings(
    enableSentry: enableSentry,
    enablePostHogLogs: enablePostHogLogs,
    sessionReplaySampleRate: sessionReplaySampleRate,
  );

  Stream<void> get onConfigChanged => kIsWeb
      ? Stream.value(null)
      : _remoteConfig.onConfigUpdated.asyncMap(
          (_) => _remoteConfig.fetchAndActivate(),
        );

  FeatureFlagsRepository({
    required this._remoteConfig,
    required this._packageInfo,
  });

  Future<void> initialize() async {
    final advancedQueriesMetadata = AdvancedQueriesMetadata();

    await _remoteConfig.setDefaults({
      latestVersionKey: _packageInfo.version,
      downloadPageURLKey: 'https://church-data-admin.firebaseapp.com/',
      releaseNotesURLKey:
          'https://github.com/Andrew-Bekhiet/church_admin/releases',
      mustForceUpdateKey: false,
      isUnderMaintenanceKey: false,
      disabledRoutesKey: '',
      enableSentryKey: true,
      enablePostHogLogsKey: true,
      sessionReplaySampleRateKey: 1,
      enablePersonNationalIdKey: false,
      enableAccountClaimingByEmailKey: true,
      enableDataChecksKey: true,
      enableAnalyticsKey: false,
      spiritualNotebookSupervisionKey: false,
      spiritualNotebookBetaKey: true,
      spiritualNotebookGroupRulesKey: false,
      spiritualNotebookRuleQuestionsKey: false,
      allowAddingCustomObjectsKey: [
        for (final type in [
          advancedQueriesMetadata.district,
          advancedQueriesMetadata.college,
          advancedQueriesMetadata.school,
          advancedQueriesMetadata.qualification,
          advancedQueriesMetadata.job,
          advancedQueriesMetadata.personType,
          advancedQueriesMetadata.church,
          advancedQueriesMetadata.father,
          advancedQueriesMetadata.hobby,
          advancedQueriesMetadata.tag,
        ])
          type.name,
      ].join(','),
    });

    await _remoteConfig.fetchAndActivate();
  }

  bool canAddCustomObjects<T>() {
    final typeName = AdvancedQueriesMetadata().allQueryablesByType[T]?.name;
    if (typeName == null) {
      return false;
    }

    final rawValue = _remoteConfig.getString(allowAddingCustomObjectsKey);

    return rawValue.split(',').contains(typeName);
  }

  Json toJson() => _remoteConfig.getAll().map(
    (key, value) => MapEntry(key, value.asString()),
  );
}
