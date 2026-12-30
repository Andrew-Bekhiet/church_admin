/// The query of a signed link opens its file to anyone who reads it.
extension UriSecretsRemoval on Uri {
  Uri removeUserInfoQueryAndFragment() =>
      Uri(scheme: scheme, host: host, port: port, path: path);
}
