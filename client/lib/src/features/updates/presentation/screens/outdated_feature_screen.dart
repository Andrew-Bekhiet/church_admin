import 'dart:async';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/widgets/session_replay_unmask.dart';
import 'package:church_admin/src/features/updates/domain/models/update_prompt_source.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class OutdatedFeatureScreen extends ConsumerWidget {
  const OutdatedFeatureScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Translations.of(context).updates;
    final featureFlagsRepo = ref.read(featureFlagsRepoProvider);
    final downloadUrl = featureFlagsRepo.downloadUrl;
    final currentVersion = ref
        .read(packageInfoPluginProvider)
        .requireValue
        .version;
    final latestVersion = featureFlagsRepo.latestVersion.toString();

    return SessionReplayUnmask(
      child: Scaffold(
        appBar: AppBar(),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 20,
            children: [
              FittedBox(child: Image.asset('assets/images/update.png')),
              Text(
                texts.outdatedFeature.message,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              FilledButton(
                onPressed: () {
                  AnalyticsService.I.track(
                    UpdateInstallTap(
                      UpdatePromptSource.outdatedFeatureScreen,
                      currentVersion: currentVersion,
                      latestVersion: latestVersion,
                    ),
                  );
                  unawaited(
                    ref.read(launcherServiceProvider).launchUrl(downloadUrl),
                  );
                },
                child: Text(texts.outdatedFeature.updateNow),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
