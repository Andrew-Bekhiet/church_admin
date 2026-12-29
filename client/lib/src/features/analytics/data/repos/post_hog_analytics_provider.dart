import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_user.dart';
import 'package:church_admin/src/core/analytics/domain/repos/analytics_provider.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/services/post_hog_client.dart';
import 'package:church_admin/src/core/utils/json_non_null_pairs.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:flutter/widgets.dart';
import 'package:posthog_flutter/posthog_flutter.dart';

class PostHogAnalyticsProvider implements AnalyticsProvider {
  static bool _leavesScreenViewsToAppRouteScreenObserver(Route<dynamic>? _) =>
      false;

  final PostHogClient _postHogClient;

  @override
  late final List<NavigatorObserver> navigatorObservers = [
    PosthogObserver(routeFilter: _leavesScreenViewsToAppRouteScreenObserver),
  ];

  Posthog get _postHog => _postHogClient.sdk;

  PostHogAnalyticsProvider(this._postHogClient);

  @override
  Future<void> initialize() async {
    final secretsService = globalProviderContainer.read(
      secretsServiceProvider,
    );

    await _postHogClient.setupUnlessAlreadySetUp(
      PostHogConfig(secretsService.postHogToken)
        ..host = secretsService.postHogHost,
    );
  }

  @override
  Future<void> identify(AnalyticsUser? user) async {
    switch (user) {
      case null:
        await _postHogClient.resetUnlessAnonymous();

      case final user:
        await _postHogClient.identifyOrUpdateProperties(
          userId: user.id,
          properties: user.properties.nonNullPairs,
        );
    }
  }

  @override
  Future<void> track(AnalyticsEvent event) async {
    await _postHog.capture(
      eventName: event.name,
      properties: event.properties.nonNullPairs,
    );
  }

  @override
  Future<void> trackScreen(String screenName, Json properties) async {
    await _postHog.screen(
      screenName: screenName,
      properties: properties.nonNullPairs,
    );
  }
}
