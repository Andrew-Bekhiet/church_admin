import 'dart:async';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/repos/feature_flags_repository.dart';
import 'package:church_admin/src/core/services/theming_service.dart';
import 'package:church_admin/src/core/widgets/session_replay_unmask.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/updates/domain/models/update_prompt_source.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pub_semver/pub_semver.dart';
import 'package:rxdart/rxdart.dart';

class UpdateAvailableWidget extends ConsumerWidget {
  static final Expando<Set<Version>> _bannerShownVersionsByFeatureFlags =
      Expando();

  const UpdateAvailableWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Translations.of(context).updates;
    final featureFlagRepo = ref.read(featureFlagsRepoProvider);
    final launcherService = ref.read(launcherServiceProvider);
    final packageInfo = ref.read(packageInfoPluginProvider).requireValue;

    final themeData = Theme.of(context);

    return SessionReplayUnmask(
      child: StreamBuilder(
        stream: featureFlagRepo.onConfigChanged
            .startWith(null)
            .map(
              (_) =>
                  featureFlagRepo.latestVersion >
                  Version.parse(packageInfo.version),
            )
            .doOnData(
              (isUpdateAvailable) => _maybeTrackFirstBannerShowOfVersion(
                featureFlagRepo,
                currentVersion: packageInfo.version,
                isUpdateAvailable: isUpdateAvailable,
              ),
            ),
        builder: (_, snapshot) {
          final releaseNotesUrl = featureFlagRepo.releaseNotesUrl;

          return AnimatedSize(
            duration: const Duration(milliseconds: 200),
            child: snapshot.data ?? false
                ? MaterialBanner(
                    content: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Text(
                        texts.updateBanner.title,
                        style: themeData.textTheme.titleLarge,
                      ),
                    ),
                    leadingPadding: const EdgeInsets.symmetric(horizontal: 8),
                    leading: const Icon(Symbols.upgrade),
                    actions: [
                      FilledButton(
                        onPressed: () {
                          AnalyticsService.I.track(
                            UpdateInstallTap(
                              UpdatePromptSource.banner,
                              currentVersion: packageInfo.version,
                              latestVersion: featureFlagRepo.latestVersion
                                  .toString(),
                            ),
                          );
                          unawaited(
                            launcherService.launchUrl(
                              featureFlagRepo.downloadUrl,
                            ),
                          );
                        },
                        child: Text(texts.updateBanner.updateNow),
                      ),
                      if (releaseNotesUrl != null)
                        FilledButton.tonal(
                          key: UpdateAvailableWidgetKeys.whatsNewButton,
                          style: themeData.filledTonalButtonStyleWorkaround,
                          onPressed: () {
                            AnalyticsService.I.track(
                              ReleaseNotesTap(
                                UpdatePromptSource.banner,
                                currentVersion: packageInfo.version,
                                latestVersion: featureFlagRepo.latestVersion
                                    .toString(),
                              ),
                            );
                            unawaited(
                              launcherService.launchUrl(releaseNotesUrl),
                            );
                          },
                          child: Text(texts.updateBanner.whatsNew),
                        ),
                    ],
                  )
                : const SizedBox.shrink(),
          );
        },
      ),
    );
  }

  void _maybeTrackFirstBannerShowOfVersion(
    FeatureFlagsRepository featureFlagRepo, {
    required String currentVersion,
    required bool isUpdateAvailable,
  }) {
    if (!isUpdateAvailable) return;

    final shownVersions =
        _bannerShownVersionsByFeatureFlags[featureFlagRepo] ??= {};
    if (!shownVersions.add(featureFlagRepo.latestVersion)) return;

    AnalyticsService.I.track(
      UpdateBannerShow(
        hasReleaseNotes: featureFlagRepo.releaseNotesUrl != null,
        currentVersion: currentVersion,
        latestVersion: featureFlagRepo.latestVersion.toString(),
      ),
    );
  }
}

abstract final class UpdateAvailableWidgetKeys extends WidgetKeys {
  static const Key whatsNewButton = ValueKey((
    UpdateAvailableWidgetKeys,
    #whatsNewButton,
  ));
}
