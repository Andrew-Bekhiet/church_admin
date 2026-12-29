import 'e2e_backend.dart';

/// Writes the records a journey starts from to the hermetic backend.
abstract final class E2eSeed {
  static Future<String> insertPerson(
    String name, {
    required String serviceName,
  }) async {
    final serviceId = await E2eBackend.serviceIdByName(serviceName);

    return _insertedValue(
      r'''
      mutation InsertPerson($name: String!, $serviceId: uuid!) {
        insertPersonsOne(object: {name: $name, services: {data: [{serviceId: $serviceId}]}}) { id }
      }
      ''',
      variables: {'name': name, 'serviceId': serviceId},
    );
  }

  static Future<String> insertPersonInFamilyWithoutAreaOrService(
    String name, {
    required String familyName,
  }) {
    return _insertedValue(
      r'''
      mutation InsertPersonInFamilyWithoutAreaOrService($name: String!, $familyName: String!) {
        insertPersonsOne(object: {name: $name, family: {data: {name: $familyName}}}) { id }
      }
      ''',
      variables: {'name': name, 'familyName': familyName},
    );
  }

  /// Inserts an area with one street and a family living on it, whose only
  /// member is [residentName]; returns the area's, street's and family's
  /// names and the area's and the resident's ids.
  static Future<
    ({
      String areaId,
      String residentId,
      String streetName,
      String familyName,
    })
  >
  insertAreaWithResident(
    String areaName, {
    required String residentName,
    required String locationTag,
  }) async {
    final streetName = 'شارع $locationTag';
    final familyName = 'عائلة $locationTag';
    final street = await E2eBackend.hasuraQuery(
      r'''
      mutation InsertStreetInNewArea($streetName: String!, $areaName: String!) {
        insertStreetsOne(object: {name: $streetName, areas: {data: [{area: {data: {name: $areaName}}}]}}) {
          id
          areas { areaId }
        }
      }
      ''',
      variables: {'streetName': streetName, 'areaName': areaName},
    );
    final insertedStreet = street['insertStreetsOne'] as Map;
    final areaId =
        ((insertedStreet['areas'] as List).single as Map)['areaId'] as String;
    final family = await E2eBackend.hasuraQuery(
      r'''
      mutation InsertFamily($familyName: String!) {
        insertFamiliesOne(object: {name: $familyName}) { id }
      }
      ''',
      variables: {'familyName': familyName},
    );
    final familyId = (family['insertFamiliesOne'] as Map)['id'] as String;
    final resident = await E2eBackend.hasuraQuery(
      r'''
      mutation InsertResident($familyId: uuid!, $areaId: uuid!, $streetId: uuid!, $name: String!) {
        insertAddressesOne(object: {familyId: $familyId, areaId: $areaId, streetId: $streetId}) { id }
        insertPersonsOne(object: {name: $name, familyId: $familyId}) { id }
      }
      ''',
      variables: {
        'familyId': familyId,
        'areaId': areaId,
        'streetId': insertedStreet['id'],
        'name': residentName,
      },
    );

    return (
      areaId: areaId,
      residentId: (resident['insertPersonsOne'] as Map)['id'] as String,
      streetName: streetName,
      familyName: familyName,
    );
  }

  static Future<String> insertPersonBornOn(
    String name, {
    required DateTime birthdate,
    required String serviceName,
  }) async {
    final serviceId = await E2eBackend.serviceIdByName(serviceName);

    return _insertedValue(
      r'''
      mutation InsertPersonBornOn($name: String!, $birthdate: date!, $serviceId: uuid!) {
        insertPersonsOne(object: {name: $name, birthdate: $birthdate, services: {data: [{serviceId: $serviceId}]}}) { id }
      }
      ''',
      variables: {
        'name': name,
        'birthdate': birthdate.toIso8601String().split('T').first,
        'serviceId': serviceId,
      },
    );
  }

  static Future<String> insertApprovedUser(
    String name, {
    required String adminOnServiceId,
  }) {
    return _insertedValue(
      r'''
      mutation InsertApprovedUser($name: String!, $serviceId: uuid!) {
        insertAuthUsersDataOne(object: {
          name: $name
          permissions: {data: [{permission: "approved"}]}
          adminOn: {data: [{adminOnService: $serviceId}]}
        }) { uid }
      }
      ''',
      variables: {'name': name, 'serviceId': adminOnServiceId},
      field: 'uid',
    );
  }

  static Future<String> insertArea(String name) {
    return _insertedValue(
      r'''
      mutation InsertArea($name: String!) {
        insertAreasOne(object: {name: $name}) { id }
      }
      ''',
      variables: {'name': name},
    );
  }

  static Future<String> insertStreet(
    String name, {
    required String areaId,
  }) {
    return _insertedValue(
      r'''
      mutation InsertStreet($name: String!, $areaId: uuid!) {
        insertStreetsOne(object: {name: $name, areas: {data: [{areaId: $areaId}]}}) { id }
      }
      ''',
      variables: {'name': name, 'areaId': areaId},
    );
  }

  static Future<String> insertStreetSharedByAreas(
    String name, {
    required List<String> areaIds,
  }) {
    return _insertedValue(
      r'''
      mutation InsertStreetSharedByAreas($name: String!, $areas: [AreasStreetsInsertInput!]!) {
        insertStreetsOne(object: {name: $name, areas: {data: $areas}}) { id }
      }
      ''',
      variables: {
        'name': name,
        'areas': [
          for (final areaId in areaIds) {'areaId': areaId},
        ],
      },
    );
  }

  static Future<String> insertFamilyWithMember(
    String familyName, {
    required String memberName,
    required String serviceId,
    required int studyYear,
    required bool isMale,
  }) {
    return _insertedValue(
      r'''
      mutation InsertFamilyWithMember(
        $familyName: String!
        $memberName: String!
        $serviceId: uuid!
        $studyYear: smallint!
        $gender: Boolean!
      ) {
        insertPersonsOne(object: {
          name: $memberName
          gender: $gender
          studyYearId: $studyYear
          workStatus: "student"
          services: {data: [{serviceId: $serviceId}]}
          family: {data: {name: $familyName}}
        }) { familyId }
      }
      ''',
      variables: {
        'familyName': familyName,
        'memberName': memberName,
        'serviceId': serviceId,
        'studyYear': studyYear,
        'gender': isMale,
      },
      field: 'familyId',
    );
  }

  static Future<String> insertPersonInFamilyOnStreet(
    String name, {
    required String familyName,
    required String streetId,
    required String areaId,
    required String serviceId,
    required int studyYear,
    required bool isMale,
  }) {
    return _insertedValue(
      r'''
      mutation InsertPersonInFamilyOnStreet(
        $name: String!
        $familyName: String!
        $streetId: uuid!
        $areaId: uuid!
        $serviceId: uuid!
        $studyYear: smallint!
        $gender: Boolean!
      ) {
        insertPersonsOne(object: {
          name: $name
          gender: $gender
          studyYearId: $studyYear
          workStatus: "student"
          services: {data: [{serviceId: $serviceId}]}
          family: {data: {
            name: $familyName
            address: {data: {areaId: $areaId, streetId: $streetId}}
          }}
        }) { id }
      }
      ''',
      variables: {
        'name': name,
        'familyName': familyName,
        'streetId': streetId,
        'areaId': areaId,
        'serviceId': serviceId,
        'studyYear': studyYear,
        'gender': isMale,
      },
    );
  }

  static Future<String> _insertedValue(
    String mutation, {
    required Map<String, dynamic> variables,
    String field = 'id',
  }) async {
    final data = await E2eBackend.hasuraQuery(mutation, variables: variables);

    return (data.values.single as Map)[field] as String;
  }
}
