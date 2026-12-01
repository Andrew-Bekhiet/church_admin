import 'package:flutter/foundation.dart';

class CoreApiConfig {
  static const String defaultBaseUrl = String.fromEnvironment(
    'CORE_API_BASE_URL',
  );

  static const String churchAdminClientApp = 'church-admin';

  final Uri baseUri;
  final String clientApp;

  bool get isConfigured =>
      baseUri.host.isNotEmpty &&
      (kReleaseMode
          ? baseUri.isScheme('https')
          : (baseUri.isScheme('https') || baseUri.isScheme('http')));

  const CoreApiConfig({
    required this.baseUri,
    this.clientApp = churchAdminClientApp,
  });

  factory CoreApiConfig.fromEnvironment() => CoreApiConfig(
    baseUri: Uri.tryParse(defaultBaseUrl) ?? Uri(),
  );
}
