import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/services/router/app_route_redirects.dart';
import 'package:church_admin/src/core/services/router/app_route_url_codec.dart';
import 'package:church_admin/src/core/services/router/exit_aware_route.dart';
import 'package:church_admin/src/core/services/router/route_guard_inputs.dart';
import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:kaisel/kaisel.dart';
import 'package:riverpod/riverpod.dart';

abstract final class AppRouter {
  static final provider = Provider<KaiselRouterConfig<AppRoute>>(
    (ref) => create(
      guardInputs: ref.watch(RouteGuardInputs.provider),
      reevaluateOn: ref.watch(routerRefreshStreamProvider),
      loggingService: ref.watch(loggingServiceProvider),
      analyticsService: ref.watch(analyticsServiceProvider),
    ),
  );

  static KaiselRouterConfig<AppRoute> create({
    required RouteGuardInputs guardInputs,
    required Listenable reevaluateOn,
    required LoggingService loggingService,
    required AnalyticsService analyticsService,
    bool withUrls = kIsWeb,
  }) {
    final redirects = AppRouteRedirects(
      inputs: guardInputs,
      loggingService: loggingService,
    );

    return KaiselRouterConfig<AppRoute>(
      initial: redirects.resolve([AppRoute.home]).first,
      builder: (context, route) => route.build(context),
      guards: [redirects.guard],
      reevaluateOn: reevaluateOn,
      onTransition: (from, to) => _notifyExitedRoutes(from, to, guardInputs),
      observers: () => [
        ...loggingService.navigatorObservers,
        ...analyticsService.navigatorObservers,
      ],
      codec: withUrls
          ? StackToConfigCodec(
              AppRouteUrlCodec(
                featureFlags: guardInputs.featureFlags,
                loggingService: loggingService,
              ),
            )
          : null,
    );
  }

  static void _notifyExitedRoutes(
    List<AppRoute> from,
    List<AppRoute> to,
    RouteGuardInputs guardInputs,
  ) {
    final exitedRoutes = from.whereNot(to.contains);
    for (final exited in exitedRoutes) {
      if (exited case final ExitAwareRoute exitAware) {
        exitAware.onExit(guardInputs);
      }
    }
  }
}
