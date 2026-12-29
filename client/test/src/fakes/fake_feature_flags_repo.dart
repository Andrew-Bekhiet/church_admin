import 'package:church_admin/src/core/logging/domain/models/logging_settings.dart';
import 'package:church_admin/src/core/repos/feature_flags_repository.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:pub_semver/pub_semver.dart';

class FakeFeatureFlagsRepo implements FeatureFlagsRepository {
  @override
  final bool enableAccountClaimingByEmail;

  @override
  final bool enableDataChecks;

  @override
  final bool enablePersonNationalId;

  @override
  final bool enableAnalytics;

  @override
  final bool enableSpiritualNotebookSupervision;

  @override
  final bool isSpiritualNotebookBeta;

  @override
  final bool enableSpiritualNotebookGroupRules;

  @override
  final bool enableSpiritualNotebookRuleQuestions;

  FakeFeatureFlagsRepo({
    this.enableAccountClaimingByEmail = true,
    this.enableDataChecks = true,
    this.enablePersonNationalId = false,
    this.enableAnalytics = true,
    this.enableSpiritualNotebookSupervision = false,
    this.isSpiritualNotebookBeta = true,
    this.enableSpiritualNotebookGroupRules = false,
    this.enableSpiritualNotebookRuleQuestions = false,
  });

  @override
  Future<void> initialize() async {}

  @override
  Set<String> get disabledRoutes => {};

  @override
  Uri get downloadUrl => Uri.base;

  @override
  String? get forceUpdateMessage => null;

  @override
  bool get isUnderMaintenance => false;

  @override
  Version get latestVersion => Version(0, 0, 0);

  @override
  String? get maintenanceMessage => null;

  @override
  bool get mustForceUpdate => false;

  @override
  bool get enableSentry => true;

  @override
  bool get enablePostHogLogs => true;

  @override
  double get sessionReplaySampleRate => 1;

  @override
  LoggingSettings get loggingSettings => LoggingSettings.defaults;

  @override
  Stream<void> get onConfigChanged => const Stream.empty();

  @override
  Uri? get releaseNotesUrl => null;

  @override
  Json toJson() => {};

  @override
  bool canAddCustomObjects<T>() {
    return true;
  }
}
