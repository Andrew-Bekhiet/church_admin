import 'dart:async';

import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/services/connectivity_service.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_bloc.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:meta/meta.dart';

class UserPersistenceService {
  static UserPersistenceService get I =>
      globalProviderContainer.read(userPersistenceServiceProvider);

  bool recordPersistence = true;

  final ConnectivityService _connectivity;
  final AuthBloc _auth;
  final FirebaseDatabase _firebaseDatabase;

  late final StreamSubscription<bool> _connectivitySubscription;

  DatabaseReference? get _lastSeenReferenceIfRecorded =>
      switch (_auth.currentUserData) {
        final user? when recordPersistence => _firebaseDatabase.ref().child(
          'Users/${user.uid}/lastSeen',
        ),
        _ => null,
      };

  UserPersistenceService({
    required this._firebaseDatabase,
    ConnectivityService? connectivityService,
    AuthBloc? auth,
  }) : _connectivity = connectivityService ?? ConnectivityService.I,
       _auth = auth ?? AuthBloc.I {
    _connectivitySubscription = _connectivity.connectivityStream.listen(
      _onConnectivityChanged,
    );
  }

  Future<void> _onConnectivityChanged(bool connected) async {
    if (!connected) return;

    await recordActive();
  }

  Future<void> recordActive() async {
    final lastSeen = _lastSeenReferenceIfRecorded;
    if (lastSeen == null) return;

    await lastSeen.set('Active');
    await lastSeen
        .onDisconnect()
        .set(ServerValue.timestamp)
        .catchError((_) => null);
  }

  Future<void> recordLastSeen() async {
    final lastSeen = _lastSeenReferenceIfRecorded;
    if (lastSeen == null) return;

    await lastSeen.set(ServerValue.timestamp);
    await lastSeen.onDisconnect().cancel();
  }

  @mustCallSuper
  Future<void> dispose() async {
    await _connectivitySubscription.cancel();
  }
}
