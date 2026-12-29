import 'dart:convert';

import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/logging/domain/models/log_record.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/services/encryption/encryption_service.dart';
import 'package:church_admin/src/features/auth/data/repos/user_data_wiper.dart';
import 'package:church_admin/src/features/auth/domain/models/auth_user.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

interface class AuthStorage {
  static AuthStorage get I => globalProviderContainer.read(authStorageProvider);

  static const String authUserKey = 'authUser';
  static const String userKey = 'user';
  static const String passwordHashKey = 'passwordHash';

  final FlutterSecureStorage _secureStorage;
  final EncryptionService _encryptionService;
  final LoggingService _loggingService;

  Future<void> _pendingSessionWrite = Future.value();

  AuthStorage({
    required this._secureStorage,
    required UserDataWiper userDataWiper,
    required this._loggingService,
    required this._encryptionService,
  }) {
    userDataWiper.register(clearAll);
  }

  Future<AuthUser?> getAuthDataFromCache() async {
    final authDataJson = await _secureStorage.read(key: authUserKey);

    return authDataJson != null
        ? AuthUser.fromJson(jsonDecode(authDataJson) as Map<String, dynamic>)
        : null;
  }

  Future<void> writeAuthDataToCache(AuthUser? authData) async {
    await _secureStorage.write(
      key: authUserKey,
      value: authData != null ? jsonEncode(authData.toJson()) : null,
    );
  }

  Future<void> writeSessionToCache(AuthUser authUser, User? user) {
    final write = _pendingSessionWrite.then<void>((_) async {
      await writeAuthDataToCache(authUser);
      await writeUserToCache(user);
    });

    _pendingSessionWrite = write.catchError(
      (Object error, StackTrace stackTrace) => _loggingService.exception(
        LogRecord(error: error, stackTrace: stackTrace),
      ),
    );

    return write;
  }

  Future<User?> getUserFromCache() async {
    final userJson = await _secureStorage.read(key: userKey);

    return userJson != null
        ? User.fromJson(jsonDecode(userJson) as Map<String, Object?>)
        : null;
  }

  Future<void> writeUserToCache(User? user) async {
    await _secureStorage.write(
      key: userKey,
      value: user != null ? jsonEncode(user.toJson()) : null,
    );
  }

  Future<String?> getPasswordHash() {
    return _secureStorage.read(key: passwordHashKey);
  }

  Future<void> saveUserPasswordHash(String email, String password) async {
    if (await _secureStorage.containsKey(key: passwordHashKey)) return;

    final derivedKey = await _encryptionService.deriveKey(
      password: password,
      salt: email.toLowerCase(),
    );

    final hashedPassword = await _encryptionService.hashPassword(
      password: password,
      keyBytes: derivedKey,
    );

    return _secureStorage.write(key: passwordHashKey, value: hashedPassword);
  }

  Future<void> clearPasswordHash() {
    return _secureStorage.delete(key: passwordHashKey);
  }

  Future<void> clearAll() async {
    await _secureStorage.delete(key: authUserKey);
    await _secureStorage.delete(key: userKey);
    await _secureStorage.delete(key: passwordHashKey);
  }
}
