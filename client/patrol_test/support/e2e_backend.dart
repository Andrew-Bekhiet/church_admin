import 'dart:convert';
import 'dart:io' show HttpStatus;

import 'package:http/http.dart' as http;

/// Talks to the hermetic backend started by `server/scripts/e2e-backend.sh`.
abstract final class E2eBackend {
  static const projectId = 'demo-church-admin';
  static const adminEmail = 'admin@e2e.test';
  static const password = 'Harness_Passw0rd';

  static final Uri authEmulator = Uri.http('localhost:9099');
  static final Uri hasuraGraphql = Uri.http('localhost:8080', '/v1/graphql');
  static const hasuraAdminSecret = 'localdevadminsecret';
  static const _verificationEmailTimeout = Duration(seconds: 30);
  static const _pollInterval = Duration(milliseconds: 500);

  static Future<void> verifyEmail(String email) async {
    final stopwatch = Stopwatch()..start();
    var codes = <Map<String, dynamic>>[];

    while (codes.isEmpty) {
      if (stopwatch.elapsed > _verificationEmailTimeout) {
        throw StateError('No verification email was sent to $email');
      }

      await Future<void>.delayed(_pollInterval);
      final response = await http.get(
        authEmulator.replace(
          path: '/emulator/v1/projects/$projectId/oobCodes',
        ),
      );
      codes = ((jsonDecode(response.body) as Map)['oobCodes'] as List)
          .cast<Map<String, dynamic>>()
          .where(
            (code) =>
                code['email'] == email && code['requestType'] == 'VERIFY_EMAIL',
          )
          .toList();
    }

    final applied = await http.get(Uri.parse(codes.last['oobLink'] as String));

    if (applied.statusCode != HttpStatus.ok) {
      throw StateError(
        'Applying the verification link failed: ${applied.body}',
      );
    }
  }

  static Future<Map<String, dynamic>> hasuraQuery(
    String query, {
    Map<String, dynamic> variables = const {},
  }) async {
    final response = await http.post(
      hasuraGraphql,
      headers: {
        'content-type': 'application/json',
        'x-hasura-admin-secret': hasuraAdminSecret,
      },
      body: jsonEncode({'query': query, 'variables': variables}),
    );
    final body = jsonDecode(response.body) as Map<String, dynamic>;

    if (body['errors'] case final errors?) {
      throw StateError('Hasura query failed: $errors');
    }

    return body['data'] as Map<String, dynamic>;
  }

  static Future<String> serviceIdByName(String serviceName) async {
    final data = await hasuraQuery(
      r'''
      query ServiceByName($serviceName: String!) {
        services(where: {name: {_eq: $serviceName}}) { id }
      }
      ''',
      variables: {'serviceName': serviceName},
    );

    return _idOfOnlyRowIn(data['services']);
  }

  static Future<String> classIdByName(String className) async {
    final data = await hasuraQuery(
      r'''
      query ClassByName($className: String!) {
        classes(where: {name: {_eq: $className}}) { id }
      }
      ''',
      variables: {'className': className},
    );

    return _idOfOnlyRowIn(data['classes']);
  }

  static Future<String> personTypeIdByName(String personTypeName) async {
    final data = await hasuraQuery(
      r'''
      query PersonTypeByName($personTypeName: String!) {
        personTypes(where: {name: {_eq: $personTypeName}}) { id }
      }
      ''',
      variables: {'personTypeName': personTypeName},
    );

    return _idOfOnlyRowIn(data['personTypes']);
  }

  static Future<Map<String, dynamic>> personById(String id) async {
    final data = await hasuraQuery(
      r'''
      query PersonById($id: uuid!) {
        personsByPk(id: $id) {
          familyId
          gender
          studyYearId
          services { serviceId }
          classes { classId }
          family { address { areaId streetId } }
        }
      }
      ''',
      variables: {'id': id},
    );

    return data['personsByPk'] as Map<String, dynamic>;
  }

  static Future<List<Map<String, dynamic>>> contactsOfFamily(
    String familyId,
  ) async {
    final data = await hasuraQuery(
      r'''
      query ContactsOfFamily($familyId: uuid!) {
        contacts(where: {familyId: {_eq: $familyId}}) { id phone personTypeId }
      }
      ''',
      variables: {'familyId': familyId},
    );

    return (data['contacts'] as List).cast<Map<String, dynamic>>();
  }

  static Future<int> familiesCount() async {
    final data = await hasuraQuery(
      'query FamiliesCount { familiesAggregate { aggregate { count } } }',
    );

    return ((data['familiesAggregate'] as Map)['aggregate'] as Map)['count']
        as int;
  }

  static Future<Set<String>> adminOnServicesOf(String uid) => _columnOfUserRows(
    uid,
    table: 'authUsersAdminOn',
    column: 'adminOnService',
  );

  static Future<Map<String, dynamic>> userByEmail(String email) async {
    final data = await hasuraQuery(
      r'''
      query UserByEmail($email: String!) {
        authUsersData(where: {email: {_eq: $email}}) {
          uid
          authId
          person { id name }
        }
      }
      ''',
      variables: {'email': email},
    );

    return (data['authUsersData'] as List).single as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>> orderByPreferencesOf(String uid) async {
    final data = await hasuraQuery(
      r'''
      query OrderByPreferencesOf($uid: uuid!) {
        usersPreferencesByPk(uid: $uid) { orderByPreferences }
      }
      ''',
      variables: {'uid': uid},
    );

    return switch (data['usersPreferencesByPk']) {
      {'orderByPreferences': final Map<String, dynamic> preferences} =>
        preferences,
      _ => const {},
    };
  }

  static Future<Set<String>> permissionsOf(String uid) => _columnOfUserRows(
    uid,
    table: 'authUsersPermissions',
    column: 'permission',
  );

  static Future<Set<String>> _columnOfUserRows(
    String uid, {
    required String table,
    required String column,
  }) async {
    final data = await hasuraQuery(
      'query (\$uid: uuid!) { $table(where: {uid: {_eq: \$uid}}) { $column } }',
      variables: {'uid': uid},
    );

    return {
      for (final row in data[table] as List) (row as Map)[column] as String,
    };
  }

  static String _idOfOnlyRowIn(dynamic rows) =>
      ((rows as List).single as Map)['id'] as String;
}
