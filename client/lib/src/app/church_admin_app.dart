import 'dart:async';

import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/notifications_providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/core/repos/sync_kv_store.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/utils/globals.dart';
import 'package:church_admin/src/core/widgets/app_switcher_privacy_cover.dart';
import 'package:church_admin/src/features/local_auth/presentation/widgets/local_auth_lock.dart';
import 'package:church_admin/src/features/notifications/domain/models/notification.dart';
import 'package:church_admin/src/features/notifications/presentation/widgets/notification_details_dialog.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/navigation/core_notification_router.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kaisel/kaisel.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart' hide Notification;
import 'package:phone_form_field/phone_form_field.dart';

class ChurchAdminApp extends ConsumerStatefulWidget {
  final KaiselRouterConfig<AppRoute> routerConfig;

  const ChurchAdminApp({required this.routerConfig, super.key});

  @override
  ConsumerState<ChurchAdminApp> createState() => _ChurchAdminAppState();
}

class _ChurchAdminAppState extends ConsumerState<ChurchAdminApp>
    with WidgetsBindingObserver {
  late final StreamSubscription<bool> _connectivityListener;
  late final StreamSubscription<Notification> _notificationsListener;
  StreamSubscription<void>? _screenCaptureAttemptsRecording;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _connectivityListener = ref
        .read(connectivityServiceProvider)
        .connectivityStream
        .distinct()
        .skip(1)
        .listen(_onConnectivityChanged);
    _notificationsListener = ref
        .read(notificationsServiceProvider)
        .onNotificationTapStream
        .listen(_onNotificationTapped);
    if (ref.read(currentPlatformServiceProvider).isIOS) {
      _screenCaptureAttemptsRecording = ref
          .read(screenCaptureAttemptsRecorderProvider)
          .recordAttemptsWhileSignedIn();
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<ThemeData>(
      stream: ref.read(themingServiceProvider).stream,
      initialData: ref.read(themingServiceProvider).theme,
      builder: (_, themeData) {
        return MaterialApp.router(
          debugShowCheckedModeBanner: false,
          theme: themeData.requireData,
          scaffoldMessengerKey: scaffoldMessengerKey,
          routerConfig: widget.routerConfig,
          // fl_chart, flutter_map, table_calendar and others still read the
          // framework's Material theme and localizations
          // ignore: deprecated_member_use
          builder: (_, child) => MaterialUiCompatibilityBridge(
            child: AppSwitcherPrivacyCover(
              child: kIsWeb
                  ? child ?? const SizedBox.shrink()
                  : LocalAuthLock(
                      router: widget.routerConfig.router,
                      protectedRoute: const HomeScreenRoute(),
                      child: child ?? const SizedBox.shrink(),
                    ),
            ),
          ),
          localizationsDelegates: const [
            ...GlobalMaterialLocalizations.delegates,
            ...PhoneFieldLocalization.delegates,
          ],
          supportedLocales: const [
            Locale('ar', 'EG'),
          ],
          locale: const Locale('ar', 'EG'),
          title: 'St Mary Church',
        );
      },
    );
  }

  @override
  void reassemble() {
    super.reassemble();

    ref.read(themingServiceProvider).applyPreferences();
  }

  void _onConnectivityChanged(bool connected) {
    final isScaffoldMessengerMounted =
        scaffoldMessengerKey.currentState?.mounted ?? false;
    final currentLifecycleState = WidgetsBinding.instance.lifecycleState;

    if (currentLifecycleState == AppLifecycleState.resumed &&
        isScaffoldMessengerMounted) {
      if (connected) {
        scaffoldMessenger?.showSnackBar(
          SnackBar(
            backgroundColor: Colors.greenAccent,
            content: Row(
              children: [
                Expanded(child: Text(t.core.connectivity.restored)),
                Icon(
                  Symbols.wifi,
                  color: Theme.of(context).primaryIconTheme.color,
                ),
              ],
            ),
          ),
        );
      } else {
        scaffoldMessenger?.showSnackBar(
          SnackBar(
            backgroundColor: Colors.redAccent,
            content: Row(
              children: [
                Expanded(child: Text(t.core.connectivity.lost)),
                Icon(
                  Symbols.wifi_off,
                  color: Theme.of(context).primaryIconTheme.color,
                ),
              ],
            ),
          ),
        );
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
        unawaited(SyncKVStore.flushAll());

      case AppLifecycleState.resumed:
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
        break;
    }
  }

  void _onNotificationTapped(Notification notification) {
    final isOpened = CoreNotificationRouter.maybeOpenFor(
      notification,
      appRouter: widget.routerConfig.router,
      featureFlags: ref.read(featureFlagsRepoProvider),
      readBootstrapCubit: () =>
          ref.read(spiritualNotebookBootstrapCubitProvider),
    );
    if (isOpened) return;

    WidgetsBinding.instance.addPostFrameCallback(
      (_) {
        final navigatorContext =
            widget.routerConfig.navigatorKey.currentContext;
        if (navigatorContext == null) return;

        showDialog<void>(
          context: navigatorContext,
          builder: (_) => NotificationDetailsDialog(notification: notification),
        );
      },
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_connectivityListener.cancel());
    unawaited(_notificationsListener.cancel());
    unawaited(_screenCaptureAttemptsRecording?.cancel());

    super.dispose();
  }
}
