import 'dart:async';

import 'package:church_admin/src/core/services/database_service.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/resolved_person_info.dart';

/// Joins the Core's `person_ref`s to Church Admin's own people, caching each
/// person found for the session.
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

  Future<ResolvedPersonInfo> resolve(String personRef) async {
    if (personRef.startsWith(ResolvedPersonInfo.corePersonPrefix)) {
      return _cache.putIfAbsent(
        personRef,
        () => ResolvedPersonInfo.unresolved(personRef),
      );
    }

    final existing = _cache[personRef];
    if (existing != null) return existing;

    final pending = _inFlight[personRef];
    if (pending != null) return pending;

    final future = _fetchAndMaybeCache(personRef);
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
    final refs = personRefs.toSet().toList();
    final resolved = await Future.wait(refs.map(resolve));

    return Map.fromIterables(refs, resolved);
  }

  // Caches the person only when Church Admin has him and no [clear] ran
  // meanwhile; a missing person or a failed read gives an uncached
  // placeholder, so a later call looks again.
  Future<ResolvedPersonInfo> _fetchAndMaybeCache(String personRef) async {
    final generation = _generation;
    final Person? person;
    try {
      person = await _databaseService.persons
          .streamSingleById(id: personRef)
          .first;
    } catch (_) {
      return ResolvedPersonInfo.unresolved(personRef);
    }
    if (person == null) return ResolvedPersonInfo.unresolved(personRef);

    final resolved = ResolvedPersonInfo.fromPerson(person);
    if (generation == _generation) _cache[personRef] = resolved;

    return resolved;
  }
}
