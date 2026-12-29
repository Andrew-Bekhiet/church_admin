import 'dart:async';

import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/local_auth/presentation/screens/biometrics_auth_screen.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kaisel/kaisel.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rxdart/rxdart.dart';

class LocalAuthLock extends ConsumerStatefulWidget {
  final KaiselRouter<AppRoute> router;
  final AppRoute protectedRoute;
  final Widget child;

  const LocalAuthLock({
    required this.router,
    required this.protectedRoute,
    required this.child,
    super.key,
  });

  @override
  ConsumerState<LocalAuthLock> createState() => _LocalAuthLockState();
}

class _LocalAuthLockState extends ConsumerState<LocalAuthLock>
    with WidgetsBindingObserver {
  final _lockNavigatorKey = GlobalKey<NavigatorState>();
  late final StreamSubscription<Object?> _authChangesListener;
  late bool _isLocked = _mustLock();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.router.addListener(_updateLock);
    _authChangesListener = Rx.merge<Object?>([
      ref.read(authBlocProvider).isSignedInStream,
      ref.read(localAuthServiceProvider).refreshUIStream,
    ]).listen((_) => _updateLock());
  }

  @override
  void didUpdateWidget(LocalAuthLock oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.router != widget.router) {
      oldWidget.router.removeListener(_updateLock);
      widget.router.addListener(_updateLock);
    }

    _isLocked = _mustLock();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        if (_isLocked)
          HeroControllerScope.none(
            key: LocalAuthLockKeys.lock,
            child: Navigator(
              key: _lockNavigatorKey,
              onGenerateRoute: (_) => MaterialPageRoute<void>(
                builder: (_) => const BiometricsAuthScreen(),
              ),
            ),
          ),
      ],
    );
  }

  @override
  Future<bool> didPopRoute() async {
    if (!_isLocked) return false;

    final handledByLock =
        await _lockNavigatorKey.currentState?.maybePop() ?? false;
    if (!handledByLock) unawaited(SystemNavigator.pop());

    return true;
  }

  void _updateLock() {
    if (!mounted) return;

    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _updateLock());

      return;
    }

    final mustLock = _mustLock();
    if (mustLock == _isLocked) return;

    setState(() => _isLocked = mustLock);
  }

  bool _mustLock() {
    final isProtectedRouteOpen =
        widget.router.stack.first == widget.protectedRoute;

    return isProtectedRouteOpen &&
        ref.read(authBlocProvider).isSignedIn &&
        ref.read(localAuthServiceProvider).shouldAuthenticate;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.router.removeListener(_updateLock);
    unawaited(_authChangesListener.cancel());
    super.dispose();
  }
}

abstract final class LocalAuthLockKeys extends WidgetKeys {
  static const Key lock = ValueKey((LocalAuthLockKeys, #lock));
}
