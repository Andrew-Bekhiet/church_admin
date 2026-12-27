import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/services/connectivity_service.dart';
import 'package:church_admin/src/core/services/user_persistence_service.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_bloc.dart';
import 'package:church_admin/src/features/auth/domain/models/auth_user.dart';
import 'package:church_admin/src/features/user_management/data/models/permissions_set.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rxdart/rxdart.dart';

import '../../fakes/mock_auth_bloc.dart';

void main() {
  const lastSeen = 'Users/uid/lastSeen';
  const active = 'Active';

  late _InMemoryRealtimeDatabase database;
  late MockAuthBloc auth;
  late BehaviorSubject<bool> connectivity;

  setUp(() {
    database = _InMemoryRealtimeDatabase();
    auth = MockAuthBloc();
    when(
      () => auth.currentUserData,
    ).thenReturn(const User(uid: 'uid', name: 'name'));
    connectivity = BehaviorSubject.seeded(false);
  });
  tearDown(() => connectivity.close());

  UserPersistenceService createUnit() {
    final unit = UserPersistenceService(
      firebaseDatabase: database,
      connectivityService: _Connectivity(connectivity),
      auth: auth,
    );
    addTearDown(unit.dispose);

    return unit;
  }

  test('an active user is seen as active until the connection drops', () async {
    await createUnit().recordActive();
    final whileConnected = database.values[lastSeen];

    database.dropConnection();

    expect(whileConnected, active);
    expect(database.values[lastSeen], ServerValue.timestamp);
  });

  test('a user who left keeps the time they left when the connection drops '
      'later', () async {
    final unit = createUnit();
    await unit.recordActive();

    await unit.recordLastSeen();
    final whenLeaving = database.values[lastSeen];
    database.values[lastSeen] = 'time of leaving';
    database.dropConnection();

    expect(whenLeaving, ServerValue.timestamp);
    expect(database.values[lastSeen], 'time of leaving');
  });

  test('a user who signs out while their leaving is being recorded keeps the '
      'time they left', () async {
    final unit = createUnit();
    await unit.recordActive();

    final leaving = unit.recordLastSeen();
    when(() => auth.currentUserData).thenReturn(null);
    await leaving;
    database.values[lastSeen] = 'time of leaving';
    database.dropConnection();

    expect(database.values[lastSeen], 'time of leaving');
  });

  test('coming online shows the user as active', () async {
    createUnit();

    connectivity.add(true);
    await pumpEventQueue();

    expect(database.values[lastSeen], active);
  });

  test('nothing is recorded while nobody is signed in', () async {
    when(() => auth.currentUserData).thenReturn(null);
    createUnit();

    connectivity.add(true);
    await pumpEventQueue();

    expect(database.values, isEmpty);
  });
}

class _Connectivity extends Fake implements ConnectivityService {
  @override
  final ValueStream<bool> connectivityStream;

  _Connectivity(this.connectivityStream);
}

class _InMemoryRealtimeDatabase extends Fake implements FirebaseDatabase {
  final Map<String, Object?> values = {};
  final Map<String, Object?> valuesOnDisconnect = {};

  @override
  DatabaseReference ref([String? path]) => _Reference(this, path ?? '');

  void dropConnection() {
    values.addAll(valuesOnDisconnect);
    valuesOnDisconnect.clear();
  }
}

class _Reference extends Fake implements DatabaseReference {
  final _InMemoryRealtimeDatabase _database;

  @override
  final String path;

  _Reference(this._database, this.path);

  @override
  DatabaseReference child(String path) => _Reference(_database, path);

  @override
  Future<void> set(Object? value) async => _database.values[path] = value;

  @override
  OnDisconnect onDisconnect() => _OnDisconnect(_database, path);
}

class _OnDisconnect extends Fake implements OnDisconnect {
  final _InMemoryRealtimeDatabase _database;
  final String _path;

  _OnDisconnect(this._database, this._path);

  @override
  Future<void> set(Object? value) async =>
      _database.valuesOnDisconnect[_path] = value;

  @override
  Future<void> cancel() async => _database.valuesOnDisconnect.remove(_path);
}
