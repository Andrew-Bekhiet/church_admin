import 'package:church_admin/church_admin.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class CoreSessionStorage {
  static const String _accessTokenKey = 'spiritual_core.session.access_token';
  static const String _refreshTokenKey = 'spiritual_core.session.refresh_token';
  static const String _expiresAtKey = 'spiritual_core.session.expires_at';
  static const String _accountIdKey = 'spiritual_core.session.account_id';

  final FlutterSecureStorage _storage;

  const CoreSessionStorage({required FlutterSecureStorage storage})
    : _storage = storage;

  Future<CoreSessionTokens?> read() async {
    final values = await Future.wait([
      _storage.read(key: _accessTokenKey),
      _storage.read(key: _refreshTokenKey),
      _storage.read(key: _expiresAtKey),
      _storage.read(key: _accountIdKey),
    ]);

    final accessToken = values[0];
    final refreshToken = values[1];
    final expiresAtRaw = values[2];
    final accountId = values[3];

    if (accessToken == null ||
        accessToken.isEmpty ||
        refreshToken == null ||
        refreshToken.isEmpty ||
        expiresAtRaw == null ||
        accountId == null) {
      return null;
    }

    final expiresAt = DateTime.tryParse(expiresAtRaw);
    if (expiresAt == null) return null;

    return CoreSessionTokens(
      accessToken: accessToken,
      refreshToken: refreshToken,
      expiresAt: expiresAt,
      accountId: accountId,
    );
  }

  Future<void> write(CoreSessionTokens tokens) => Future.wait([
    _storage.write(key: _accessTokenKey, value: tokens.accessToken),
    _storage.write(key: _refreshTokenKey, value: tokens.refreshToken),
    _storage.write(
      key: _expiresAtKey,
      value: tokens.expiresAt.toUtc().toIso8601String(),
    ),
    _storage.write(key: _accountIdKey, value: tokens.accountId),
  ]);

  Future<void> clear() => Future.wait([
    _storage.delete(key: _accessTokenKey),
    _storage.delete(key: _refreshTokenKey),
    _storage.delete(key: _expiresAtKey),
    _storage.delete(key: _accountIdKey),
  ]);
}
