import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/controllers/router_refresh_stream.dart';
import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/services/router/app_route_redirects.dart';
import 'package:church_admin/src/core/services/router/app_route_url_codec.dart';
import 'package:church_admin/src/core/services/router/exit_aware_route.dart';
import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:kaisel/kaisel.dart';

final KaiselRouterConfig<AppRoute> $appRouter = AppRouter.create();

abstract final class AppRouter {
  static KaiselRouterConfig<AppRoute> create({
    bool withUrls = kIsWeb,
  }) => KaiselRouterConfig<AppRoute>(
    initial: AppRouteRedirects.resolve([AppRoute.home]).first,
    builder: (context, route) => route.build(context),
    guards: const [AppRouteRedirects.guard],
    reevaluateOn: RouterRefreshStream.I,
    onTransition: _notifyExitedRoutes,
    observers: () => [
      ...LoggingService.I.navigatorObservers,
      ...AnalyticsService.I.navigatorObservers,
    ],
    codec: withUrls ? const StackToConfigCodec(AppRouteUrlCodec()) : null,
  );

  static void _notifyExitedRoutes(List<AppRoute> from, List<AppRoute> to) {
    final exitedRoutes = from.whereNot(to.contains);
    for (final exited in exitedRoutes) {
      if (exited case final ExitAwareRoute exitAware) exitAware.onExit();
    }
  }
}
