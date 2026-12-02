import 'dart:async';

import 'package:church_admin/church_admin.dart';

class PersonDirectoryResolver {
  final DatabaseService _databaseService;
  final Map<String, ResolvedPersonInfo> _cache = {};
  final Map<String, Future<ResolvedPersonInfo>> _inFlight = {};
  int _generation = 0;

  PersonDirectoryResolver({required this._databaseService});

  Future<void> clear() async {
    _generation++;
    _cache.clear();
    _inFlight.clear();
  }

  ResolvedPersonInfo? cached(String personRef) => _cache[personRef];

  Future<ResolvedPersonInfo> resolve(String personRef) async {
    if (personRef.startsWith(CohortMemberSummary.corePersonPrefix)) {
      return _cache.putIfAbsent(
        personRef,
        () => ResolvedPersonInfo.coreOnly(personRef),
      );
    }

    final existing = _cache[personRef];
    if (existing != null) return existing;

    final pending = _inFlight[personRef];
    if (pending != null) return pending;

    final future = _fetchAndCache(personRef);
    _inFlight[personRef] = future;

    return future.whenComplete(() {
      if (identical(_inFlight[personRef], future)) {
        unawaited(_inFlight.remove(personRef));
      }
    });
  }

  Future<Map<String, ResolvedPersonInfo>> resolveAll(
    Iterable<String> personRefs,
  ) async {
    final results = <String, ResolvedPersonInfo>{};
    await Future.wait([
      for (final ref in personRefs.toSet())
        resolve(ref).then((info) {
          results[ref] = info;
        }),
    ]);

    return results;
  }

  Future<ResolvedPersonInfo> _fetchAndCache(String personRef) async {
    final generation = _generation;
    try {
      final person = await _databaseService.persons
          .streamSingleById(id: personRef)
          .first;
      if (person != null) {
        final resolved = ResolvedPersonInfo(
          personRef: personRef,
          displayName: person.name,
          isCoreOnly: false,
          phone:
              person.contacts.firstOrNull?.phone ??
              person.familyContacts.firstOrNull?.contact.phone,
          birthDate: person.birthdate?.toIso8601String().split('T').first,
        );
        if (generation == _generation) {
          _cache[personRef] = resolved;
        }

        return resolved;
      }
    } catch (_) {
      return ResolvedPersonInfo(
        personRef: personRef,
        displayName: personRef,
        isCoreOnly: false,
      );
    }

    return ResolvedPersonInfo(
      personRef: personRef,
      displayName: personRef,
      isCoreOnly: false,
    );
  }
}
