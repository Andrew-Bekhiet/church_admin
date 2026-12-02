import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockDatabaseService extends Mock implements DatabaseService {}

class _MockPersonsDAO extends Mock implements PersonsDAO {}

void main() {
  group('PersonDirectoryResolver', () {
    late _MockDatabaseService databaseService;
    late _MockPersonsDAO personsDao;
    late PersonDirectoryResolver resolver;

    setUp(() {
      databaseService = _MockDatabaseService();
      personsDao = _MockPersonsDAO();
      when(() => databaseService.persons).thenReturn(personsDao);
      resolver = PersonDirectoryResolver(databaseService: databaseService);
    });

    test(
      'resolves core-only references locally without querying the database',
      () async {
        const coreRef = '${CohortMemberSummary.corePersonPrefix}abc-123';

        final resolved = await resolver.resolve(coreRef);

        expect(resolved.personRef, coreRef);
        expect(resolved.isCoreOnly, isTrue);
        expect(resolved.displayName, ResolvedPersonInfo.coreOnlyFallbackName);
        expect(resolver.cached(coreRef), resolved);
        verifyNever(() => personsDao.streamSingleById(id: any(named: 'id')));
      },
    );

    test(
      'caches resolved persons and deduplicates concurrent resolve calls into a single database stream read',
      () async {
        const personId = 'person-1';
        final person = Person(
          id: personId,
          name: 'Mina Adel',
          birthdate: DateTime.utc(2012, 5, 14),
        );
        final controller = StreamController<Person?>();
        addTearDown(controller.close);
        int streamReads = 0;

        when(() => personsDao.streamSingleById(id: personId)).thenAnswer((_) {
          streamReads++;

          return controller.stream;
        });

        final firstCall = resolver.resolve(personId);
        final secondCall = resolver.resolve(personId);
        controller.add(person);

        final results = await Future.wait([firstCall, secondCall]);
        final cachedCall = await resolver.resolve(personId);

        expect(results.first.personRef, personId);
        expect(results.first.displayName, person.name);
        expect(results.first.isCoreOnly, isFalse);
        expect(results.first.birthDate, '2012-05-14');
        expect(results.last, results.first);
        expect(cachedCall, results.first);
        expect(resolver.cached(personId), results.first);
        expect(streamReads, 1);
      },
    );

    test(
      'clear removes cached entries and prevents an in-flight fetch from repopulating the cache',
      () async {
        const cachedId = 'person-cached';
        const inFlightId = 'person-in-flight';
        final inFlightController = StreamController<Person?>();
        addTearDown(inFlightController.close);

        when(() => personsDao.streamSingleById(id: cachedId)).thenAnswer(
          (_) => Stream.value(Person(id: cachedId, name: 'Cached Person')),
        );
        when(
          () => personsDao.streamSingleById(id: inFlightId),
        ).thenAnswer((_) => inFlightController.stream);

        await resolver.resolve(cachedId);
        expect(resolver.cached(cachedId), isNotNull);

        final inFlightFuture = resolver.resolve(inFlightId);
        await resolver.clear();

        expect(resolver.cached(cachedId), isNull);

        inFlightController.add(Person(id: inFlightId, name: 'Late Person'));
        final resolved = await inFlightFuture;

        expect(resolved.displayName, 'Late Person');
        expect(resolver.cached(inFlightId), isNull);
      },
    );
  });
}
