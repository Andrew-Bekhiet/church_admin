import 'dart:async';

import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/logging/domain/models/log_record.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/services/router/redirect_loop_exception.dart';
import 'package:church_admin/src/core/services/router/route_guard_inputs.dart';
import 'package:collection/collection.dart';

class AppRouteRedirects {
  static const int _maxRedirects = 5;

  final RouteGuardInputs _inputs;
  final LoggingService _loggingService;

  const AppRouteRedirects({
    required this._inputs,
    required this._loggingService,
  });

  List<AppRoute> guard(
    List<AppRoute> _,
    List<AppRoute> proposed,
  ) => resolve(proposed);

  List<AppRoute> resolve(List<AppRoute> stack) {
    List<AppRoute> resolved = stack;
    for (int hop = 0; hop < _maxRedirects; hop++) {
      final redirected = _maybeRedirectOnce(resolved);
      if (redirected == null) return resolved;

      resolved = redirected;
    }

    final redirectsStillPending = _maybeRedirectOnce(resolved) != null;
    if (redirectsStillPending) {
      unawaited(
        _loggingService.error(
          LogRecord(error: RedirectLoopException(resolved)),
        ),
      );
    }

    return resolved;
  }

  List<AppRoute>? _maybeRedirectOnce(List<AppRoute> stack) =>
      _maybeRedirectByFeatureFlags(stack) ??
      stack
          .mapIndexed(
            (index, route) => switch (route.redirect(_inputs)) {
              final target? => _redirectRouteAt(stack, index, target),
              null => null,
            },
          )
          .nonNulls
          .firstOrNull;

  List<AppRoute>? _maybeRedirectByFeatureFlags(List<AppRoute> stack) {
    final featureFlags = _inputs.featureFlags;

    if (featureFlags.mustForceUpdate) {
      return _goUnlessAlreadyThere(stack, const ForceUpdateRoute());
    }

    if (featureFlags.isUnderMaintenance) {
      return _goUnlessAlreadyThere(stack, const UnderMaintenanceRoute());
    }

    final topRouteIsDisabled = featureFlags.disabledRoutes.contains(
      stack.last.routeName,
    );
    if (topRouteIsDisabled) {
      return [...stack.take(stack.length - 1), const OutdatedFeatureRoute()];
    }

    return null;
  }

  List<AppRoute>? _goUnlessAlreadyThere(
    List<AppRoute> stack,
    AppRoute target,
  ) {
    final isAlreadyThere = stack.length == 1 && stack.single == target;

    return isAlreadyThere ? null : target.breadcrumbs;
  }

  List<AppRoute> _redirectRouteAt(
    List<AppRoute> stack,
    int index,
    AppRoute target,
  ) {
    if (index == 0) return target.breadcrumbs;

    final below = stack.take(index).toList();
    final existingTargetIndex = below.indexOf(target);
    if (existingTargetIndex != -1) {
      return below.sublist(0, existingTargetIndex + 1);
    }

    return [...below, target];
  }
}
