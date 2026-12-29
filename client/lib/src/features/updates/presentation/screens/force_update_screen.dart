import 'dart:async';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/services/theming_service.dart';
import 'package:church_admin/src/core/widgets/session_replay_unmask.dart';
import 'package:church_admin/src/features/updates/domain/models/update_prompt_source.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class ForceUpdateScreen extends ConsumerWidget {
  const ForceUpdateScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Translations.of(context).updates;
    final featureFlagsRepo = ref.read(featureFlagsRepoProvider);
    final currentVersion = ref
        .read(packageInfoPluginProvider)
        .requireValue
        .version;
    final latestVersion = featureFlagsRepo.latestVersion.toString();
    final releaseNotesUrl = featureFlagsRepo.releaseNotesUrl;

    final forceUpdateMessage = featureFlagsRepo.forceUpdateMessage;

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
                texts.forceUpdate.title,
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
                    ref
                        .read(launcherServiceProvider)
                        .launchUrl(featureFlagsRepo.downloadUrl),
                  );
                },
                child: Text(texts.forceUpdate.updateNow),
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
                    unawaited(
                      ref
                          .read(launcherServiceProvider)
                          .launchUrl(releaseNotesUrl),
                    );
                  },
                  child: Text(texts.forceUpdate.whatsNew),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
