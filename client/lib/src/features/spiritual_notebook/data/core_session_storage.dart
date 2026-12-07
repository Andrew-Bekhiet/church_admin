import 'package:church_admin/church_admin.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class CoreSessionStorage {
  static const String _accessTokenKey =
      'spiritualNotebook.coreSession.accessToken';
  static const String _refreshTokenKey =
      'spiritualNotebook.coreSession.refreshToken';
  static const String _expiresAtKey = 'spiritualNotebook.coreSession.expiresAt';
  static const String _accountIdKey = 'spiritualNotebook.coreSession.accountId';
  static const String _firebaseUidKey =
      'spiritualNotebook.coreSession.firebaseUid';

  static const List<String> _keys = [
    _accessTokenKey,
    _refreshTokenKey,
    _expiresAtKey,
    _accountIdKey,
    _firebaseUidKey,
  ];

  /// Where earlier builds kept the session; deleted once, so no old refresh
  /// token stays in the Keychain or Keystore.
  static const List<String> _legacyKeys = [
    'spiritual_core.session.access_token',
    'spiritual_core.session.refresh_token',
    'spiritual_core.session.expires_at',
    'spiritual_core.session.account_id',
  ];

  final FlutterSecureStorage _storage;
  late final Future<void> _legacyKeysDeleted = Future.wait([
    for (final key in _legacyKeys) _storage.delete(key: key),
  ]);

  CoreSessionStorage({required this._storage});

  Future<CoreSessionTokens?> read() async {
    await _legacyKeysDeleted;
    final (
      accessToken,
      refreshToken,
      expiresAtRaw,
      accountId,
      firebaseUid,
    ) = await (
      _storage.read(key: _accessTokenKey),
      _storage.read(key: _refreshTokenKey),
      _storage.read(key: _expiresAtKey),
      _storage.read(key: _accountIdKey),
      _storage.read(key: _firebaseUidKey),
    ).wait;

    if (accessToken == null ||
        accessToken.isEmpty ||
        refreshToken == null ||
        refreshToken.isEmpty ||
        accountId == null ||
        firebaseUid == null ||
        firebaseUid.isEmpty) {
      return null;
    }

    final expiresAt = DateTime.tryParse(expiresAtRaw ?? '');
    if (expiresAt == null) return null;

    return CoreSessionTokens(
      accessToken: accessToken,
      refreshToken: refreshToken,
      expiresAt: expiresAt,
      accountId: accountId,
      firebaseUid: firebaseUid,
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
    _storage.write(key: _firebaseUidKey, value: tokens.firebaseUid),
  ]);

  Future<void> clear() =>
      Future.wait([for (final key in _keys) _storage.delete(key: key)]);
}
