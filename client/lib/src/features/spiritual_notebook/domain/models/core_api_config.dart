class CoreApiConfig {
  static const String defaultBaseUrl = String.fromEnvironment(
    'CORE_API_BASE_URL',
    defaultValue: 'https://139-99-105-53.sslip.io',
  );

  static const String churchAdminClientApp = 'church-admin';

  final Uri baseUri;
  final String clientApp;

  const CoreApiConfig({
    required this.baseUri,
    this.clientApp = churchAdminClientApp,
  });

  factory CoreApiConfig.fromEnvironment() => CoreApiConfig(
    baseUri: Uri.parse(defaultBaseUrl),
  );
}
