import 'dart:async';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/repos/feature_flags_repository.dart';
import 'package:church_admin/src/core/services/launcher_service.dart';
import 'package:church_admin/src/core/services/theming_service.dart';
import 'package:church_admin/src/core/widgets/session_replay_unmask.dart';
import 'package:church_admin/src/features/updates/domain/models/update_prompt_source.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class ForceUpdateScreen extends ConsumerWidget {
  final FeatureFlagsRepository _featureFlagsRepo;
  final LauncherService _launcherService;

  ForceUpdateScreen({
    FeatureFlagsRepository? featureFlagsRepo,
    LauncherService? launcherService,
    super.key,
  }) : _featureFlagsRepo = featureFlagsRepo ?? FeatureFlagsRepository.I,
       _launcherService = launcherService ?? LauncherService.I;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentVersion = ref
        .read(packageInfoPluginProvider)
        .requireValue
        .version;
    final latestVersion = _featureFlagsRepo.latestVersion.toString();
    final releaseNotesUrl = _featureFlagsRepo.releaseNotesUrl;

    final forceUpdateMessage = _featureFlagsRepo.forceUpdateMessage;

    return SessionReplayUnmask(
      child: Scaffold(
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 20,
            children: [
              FittedBox(child: Image.asset('assets/images/update.png')),
              Text(
                'يوجد تحديث جديد متاح!',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              if (forceUpdateMessage != null)
                Text(
                  forceUpdateMessage,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              FilledButton(
                onPressed: () {
                  AnalyticsService.I.track(
                    UpdateInstallTap(
                      UpdatePromptSource.forceUpdateScreen,
                      currentVersion: currentVersion,
                      latestVersion: latestVersion,
                    ),
                  );
                  unawaited(
                    _launcherService.launchUrl(_featureFlagsRepo.downloadUrl),
                  );
                },
                child: const Text('تحديث الآن'),
              ),
              if (releaseNotesUrl != null)
                FilledButton.tonal(
                  style: Theme.of(context).filledTonalButtonStyleWorkaround,
                  onPressed: () {
                    AnalyticsService.I.track(
                      ReleaseNotesTap(
                        UpdatePromptSource.forceUpdateScreen,
                        currentVersion: currentVersion,
                        latestVersion: latestVersion,
                      ),
                    );
                    unawaited(_launcherService.launchUrl(releaseNotesUrl));
                  },
                  child: const Text('ما الجديد؟'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
