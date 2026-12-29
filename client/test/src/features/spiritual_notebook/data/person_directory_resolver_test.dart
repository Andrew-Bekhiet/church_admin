import 'dart:async';

import 'package:church_admin/src/core/services/database/gql_definintions/persons_dao.dart';
import 'package:church_admin/src/core/services/database_service.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/person_directory_resolver.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/resolved_person_info.dart';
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
      'a core: person, unknown to Church Admin, shows as joined from the app',
      () async {
        const coreRef = '${ResolvedPersonInfo.corePersonPrefix}abc-123';

        final resolved = await resolver.resolve(coreRef);

        expect(resolved.personRef, coreRef);
        expect(resolved.isCoreOnly, isTrue);
        expect(resolved.displayName, ResolvedPersonInfo.coreOnlyFallbackName);
      },
    );

    test(
      "a Church Admin person resolves to his own name and stays cached",
      () async {
        const personId = 'person-1';
        final person = Person(
          id: personId,
          name: 'Mina Adel',
          birthdate: DateTime.utc(2012, 5, 14),
        );
        final controller = StreamController<Person?>();
        addTearDown(controller.close);
        when(
          () => personsDao.streamSingleById(id: personId),
        ).thenAnswer((_) => controller.stream);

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
      },
    );

    test('a person Church Admin does not hold shows his ref and is looked up '
        'again later', () async {
      when(
        () => personsDao.streamSingleById(id: 'gone'),
      ).thenAnswer((_) => Stream.value(null));

      final resolved = await resolver.resolve('gone');
      when(
        () => personsDao.streamSingleById(id: 'gone'),
      ).thenAnswer((_) => Stream.value(Person(id: 'gone', name: 'Back Again')));
      final later = await resolver.resolve('gone');

      expect(resolved, ResolvedPersonInfo.unresolved('gone'));
      expect(later.displayName, 'Back Again');
    });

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
        final inFlightFuture = resolver.resolve(inFlightId);
        await resolver.clear();
        inFlightController.add(Person(id: inFlightId, name: 'Late Person'));
        final resolved = await inFlightFuture;
        when(() => personsDao.streamSingleById(id: cachedId)).thenAnswer(
          (_) => Stream.value(Person(id: cachedId, name: 'Renamed Person')),
        );
        when(() => personsDao.streamSingleById(id: inFlightId)).thenAnswer(
          (_) => Stream.value(Person(id: inFlightId, name: 'Fresh Person')),
        );

        expect(resolved.displayName, 'Late Person');
        expect(
          (await resolver.resolve(cachedId)).displayName,
          'Renamed Person',
        );
        expect(
          (await resolver.resolve(inFlightId)).displayName,
          'Fresh Person',
        );
      },
    );
  });
}
