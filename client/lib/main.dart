import 'dart:async';

import 'package:church_admin/src/app/church_admin_app.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/services/font_licenses.dart';
import 'package:church_admin/src/core/services/router/app_router.dart';
import 'package:church_admin/src/core/widgets/church_admin_splash_screen.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_bloc.dart';
import 'package:church_admin/src/features/auth/data/repos/access_change_cache_wiper.dart';
import 'package:church_admin/src/features/initialization/application/initialization_service.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' hide Notification;
import 'package:material_ui/material_ui.dart';
import 'package:posthog_flutter/posthog_flutter.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

Future<void> main() async {
  FlutterNativeSplash.preserve(
    widgetsBinding: WidgetsFlutterBinding.ensureInitialized(),
  );
  FontLicenses.register();

  try {
    await InitializationService.I.initialize();
  } catch (e, stackTrace) {
    unawaited(Sentry.captureException(e, stackTrace: stackTrace));
  }

  runApp(
    UncontrolledProviderScope(
      container: globalProviderContainer,
      child: PostHogWidget(
        child: SentryWidget(child: const ChurchAdminSplashScreen()),
      ),
    ),
  );
  FlutterNativeSplash.remove();

  await AuthBloc.I.loaded;
  await globalProviderContainer.read(AccessChangeCacheWiper.provider).settled;

  runApp(
    UncontrolledProviderScope(
      container: globalProviderContainer,
      child: PostHogWidget(
        child: SentryWidget(
          child: ChurchAdminApp(
            routerConfig: $appRouter,
          ),
        ),
      ),
    ),
  );
}
