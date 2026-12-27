import 'package:church_admin/default_firebase_options.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/services/secrets/secrets_service.dart';
import 'package:church_admin/src/features/initialization/data/repos/initializer.dart';
import 'package:church_admin/src/features/notifications/application/notifications_service_callbacks.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod/riverpod.dart';

class FirebaseInit implements Initializer {
  static const int _authEmulatorPort = 9099;
  static const int _functionsEmulatorPort = 5001;
  static const int _databaseEmulatorPort = 9000;

  final String? kEmulatorsHost;
  final bool mapLocalhostToAndroidEmulatorHost;

  const FirebaseInit({
    required this.mapLocalhostToAndroidEmulatorHost,
    this.kEmulatorsHost,
  });

  @override
  Future<void> initialize(Ref ref) async {
    await _initFirebaseApp();

    await _initFirebaseAppCheck(ref.read(secretsServiceProvider));

    _initFirebaseFirebaseCloudMessaging();

    if (kEmulatorsHost case final kEmulatorsHost?
        when kEmulatorsHost.isNotEmpty && kDebugMode) {
      await _initializeFirebaseEmulators(kEmulatorsHost);
    }
  }

  Future<void> _initFirebaseApp() async {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }

  Future<void> _initFirebaseAppCheck(SecretsService secrets) async {
    await FirebaseAppCheck.instance.activate(
      providerAndroid: kDebugMode
          ? const AndroidDebugProvider()
          : const AndroidPlayIntegrityProvider(),
      providerApple: kDebugMode
          ? const AppleDebugProvider()
          : const AppleAppAttestWithDeviceCheckFallbackProvider(),
      providerWeb: ReCaptchaV3Provider(secrets.webRecaptchaSiteKey),
    );

    if (kDebugMode) {
      await FirebaseAuth.instance.setSettings(
        forceRecaptchaFlow: kDebugMode,
      );
    }

    await FirebaseAppCheck.instance.setTokenAutoRefreshEnabled(true);
  }

  Future<void> _initializeFirebaseEmulators(String kEmulatorsHost) async {
    await FirebaseAuth.instance.useAuthEmulator(
      kEmulatorsHost,
      _authEmulatorPort,
      automaticHostMapping: mapLocalhostToAndroidEmulatorHost,
    );
    FirebaseFunctions.instanceFor(
      region: 'europe-west6',
    ).useFunctionsEmulator(
      kEmulatorsHost,
      _functionsEmulatorPort,
      automaticHostMapping: mapLocalhostToAndroidEmulatorHost,
    );
    FirebaseFunctions.instance.useFunctionsEmulator(
      kEmulatorsHost,
      _functionsEmulatorPort,
      automaticHostMapping: mapLocalhostToAndroidEmulatorHost,
    );
    FirebaseDatabase.instance.useDatabaseEmulator(
      kEmulatorsHost,
      _databaseEmulatorPort,
      automaticHostMapping: mapLocalhostToAndroidEmulatorHost,
    );
  }

  void _initFirebaseFirebaseCloudMessaging() {
    FirebaseMessaging.onBackgroundMessage(
      NotificationsServiceCallbacks.onBackgroundMessageReceived,
    );
  }
}
