import 'package:church_admin/church_admin.dart';

class PersonDirectoryResolver {
  final DatabaseService _databaseService;
  final Map<String, ResolvedPersonInfo> _cache = {};

  PersonDirectoryResolver({required this._databaseService});

  Future<void> clear() async {
    _cache.clear();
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
        _cache[personRef] = resolved;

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
}
