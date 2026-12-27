import 'dart:async';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/logging/domain/models/log_record.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/services/theming_service.dart';
import 'package:church_admin/src/core/widgets/session_replay_unmask.dart';
import 'package:church_admin/src/features/download_app/domain/models/download_platform.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class DownloadAppScreen extends ConsumerWidget {
  const DownloadAppScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Translations.of(context).downloadApp;

    return SessionReplayUnmask(
      child: Scaffold(
        appBar: AppBar(
          title: Text(texts.downloadAppScreen.title),
        ),
        body: Center(
          child: Flex(
            direction: MediaQuery.orientationOf(context) == Orientation.portrait
                ? Axis.vertical
                : Axis.horizontal,
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              FilledButton.tonalIcon(
                style: Theme.of(context).filledTonalButtonStyleWorkaround,
                onPressed: () =>
                    _downloadApp(context, ref, DownloadPlatform.android),
                icon: const Icon(Symbols.android),
                label: Text(texts.downloadAppScreen.downloadAndroid),
              ),
              FilledButton.tonalIcon(
                style: Theme.of(context).filledTonalButtonStyleWorkaround,
                onPressed: () =>
                    _downloadApp(context, ref, DownloadPlatform.ios),
                icon: const Icon(Symbols.ios),
                label: Text(texts.downloadAppScreen.downloadIos),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _downloadApp(
    BuildContext context,
    WidgetRef ref,
    DownloadPlatform platform,
  ) async {
    final launcherService = ref.read(launcherServiceProvider);

    AnalyticsService.I.track(AppDownloadTap(platform));

    final String url = await _showLoadingLinkDialog(
      context,
      _getAndTrackDownloadLink(ref, platform),
    );

    unawaited(launcherService.launchUrl(Uri.parse(url)));
  }

  Future<String> _getAndTrackDownloadLink(
    WidgetRef ref,
    DownloadPlatform platform,
  ) async {
    final String url;
    try {
      url = await ref
          .read(functionsServiceProvider)
          .getAppDownloadLink(platform.name);
    } catch (_) {
      AnalyticsService.I.track(
        AppDownloadLinkFetchFinish(platform, isSuccess: false),
      );
      rethrow;
    }

    AnalyticsService.I.track(
      AppDownloadLinkFetchFinish(platform, isSuccess: true),
    );

    return url;
  }

  Future<T> _showLoadingLinkDialog<T>(BuildContext context, Future<T> future) {
    final texts = Translations.of(context).downloadApp;
    final completer = Completer<T>();

    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: FutureBuilder(
          future: future,
          builder: (context, snapshot) {
            if (snapshot.error case final error?) {
              unawaited(
                LoggingService.I.error(
                  LogRecord(
                    moduleName: '$DownloadAppScreen',
                    eventName: 'getAppDownloadLink',
                    error: error,
                    stackTrace: snapshot.stackTrace,
                  ),
                ),
              );

              completer.completeError(error);

              return Text(
                texts.downloadAppScreen.linkFailed,
              );
            }

            if (snapshot.connectionState == ConnectionState.done) {
              WidgetsBinding.instance.addPostFrameCallback(
                (_) => Navigator.of(context).pop(),
              );

              completer.complete(snapshot.data);

              return Text(texts.downloadAppScreen.downloading);
            }

            return Row(
              children: [
                const CircularProgressIndicator(),
                const SizedBox(width: 10),
                Expanded(child: Text(texts.downloadAppScreen.loadingLink)),
              ],
            );
          },
        ),
      ),
    );

    return completer.future;
  }
}
