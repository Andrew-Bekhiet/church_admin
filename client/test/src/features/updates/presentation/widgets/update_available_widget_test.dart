import 'dart:async';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/features/updates/presentation/widgets/update_available_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:pub_semver/pub_semver.dart';

import '../../../../fakes/fake_feature_flags_repo.dart';
import '../../../../fakes/fake_logging_service.dart';
import '../../../../fakes/recording_analytics_provider.dart';
import '../../../../shown_texts.dart';
import '../../../../test_provider_scope.dart';

class _NewerVersionFeatureFlagsRepo extends FakeFeatureFlagsRepo {
  @override
  final Version latestVersion = _latestVersion;
}

class _ChangingFeatureFlagsRepo extends FakeFeatureFlagsRepo {
  final Stream<void> configChanges;
  Version latest = Version(1, 0, 0);
  Uri? releaseNotes;

  _ChangingFeatureFlagsRepo(this.configChanges);

  @override
  Version get latestVersion => latest;

  @override
  Uri? get releaseNotesUrl => releaseNotes;

  @override
  Stream<void> get onConfigChanged => configChanges;
}

const installedVersion = '1.0.0';
final _latestVersion = Version(2, 0, 0);

void main() {
  late RecordingAnalyticsProvider analytics;

  setUp(() {
    analytics = RecordingAnalyticsProvider();
    initGlobalProviderContainer([
      featureFlagsRepoProvider.overrideWithValue(
        _NewerVersionFeatureFlagsRepo(),
      ),
      packageInfoPluginProvider.overrideWith(
        (_) => PackageInfo(
          appName: 'church_admin',
          packageName: 'church_admin',
          version: installedVersion,
          buildNumber: '1',
        ),
      ),
      analyticsServiceProvider.overrideWithValue(
        AnalyticsService([analytics], FakeLoggingService()),
      ),
    ]);
  });

  tearDown(resetGlobalProviderContainer);

  testWidgets(
    'showing the update banner again for the same version is tracked once',
    (tester) async {
      await tester.pumpWidget(
        TestProviderScope(
          child: TranslationProvider(
            child: const MaterialApp(
              home: Scaffold(body: UpdateAvailableWidget()),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.pumpWidget(
        TestProviderScope(
          child: TranslationProvider(
            child: const MaterialApp(home: Scaffold(body: SizedBox())),
          ),
        ),
      );
      await tester.pumpWidget(
        TestProviderScope(
          child: TranslationProvider(
            child: const MaterialApp(
              home: Scaffold(body: UpdateAvailableWidget()),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(analytics.trackedEvents, [
        isA<UpdateBannerShow>()
            .having((e) => e.currentVersion, 'currentVersion', installedVersion)
            .having(
              (e) => e.latestVersion,
              'latestVersion',
              _latestVersion.toString(),
            ),
      ]);
    },
  );

  testWidgets(
    'the banner show reports release notes exactly when the button is shown',
    (tester) async {
      final configChanges = StreamController<void>.broadcast();
      addTearDown(configChanges.close);
      final repo = _ChangingFeatureFlagsRepo(configChanges.stream);
      initGlobalProviderContainer([
        featureFlagsRepoProvider.overrideWithValue(repo),
        packageInfoPluginProvider.overrideWith(
          (_) => PackageInfo(
            appName: 'church_admin',
            packageName: 'church_admin',
            version: installedVersion,
            buildNumber: '1',
          ),
        ),
        analyticsServiceProvider.overrideWithValue(
          AnalyticsService([analytics], FakeLoggingService()),
        ),
      ]);
      await tester.pumpWidget(
        TestProviderScope(
          child: TranslationProvider(
            child: const MaterialApp(
              home: Scaffold(body: UpdateAvailableWidget()),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final whatsNewButton = find.byKey(
        UpdateAvailableWidgetKeys.whatsNewButton,
      );
      repo
        ..latest = _latestVersion
        ..releaseNotes = Uri.parse('https://example.com/release-notes');
      configChanges.add(null);
      await tester.pumpAndSettle();

      expect(
        analytics.trackedEventsOf<UpdateBannerShow>().single,
        isA<UpdateBannerShow>().having(
          (e) => e.hasReleaseNotes,
          'hasReleaseNotes',
          whatsNewButton.evaluate().isNotEmpty,
        ),
      );
      expect(tester.textIn(whatsNewButton), 'ما الجديد؟');
    },
  );
}
