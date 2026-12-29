import 'package:church_admin/src/features/entity_kit/domain/object_edit/object_update_not_saved_exception.dart';
import 'package:church_admin/src/features/entity_kit/domain/object_edit/save_refusal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:graphql/client.dart';

void main() {
  OperationException serverError(String code) => OperationException(
    graphqlErrors: [
      GraphQLError(message: code, extensions: {'code': code}),
    ],
  );

  test('a row the permission rejects is a refusal', () {
    expect(
      SaveRefusal.maybeOf(serverError('permission-error'))?.code,
      'permission-error',
    );
  });

  test('an update that fits no row is a refusal', () {
    expect(
      SaveRefusal.maybeOf(const ObjectUpdateNotSavedException('id'))?.code,
      'no-row-changed',
    );
  });

  test('any other failure is none', () {
    for (final error in [
      serverError('constraint-violation'),
      OperationException(
        linkException: NetworkException(
          uri: Uri.parse('https://server.test'),
          originalException: 'offline',
        ),
      ),
      Exception('offline'),
      null,
    ]) {
      expect(SaveRefusal.maybeOf(error), isNull, reason: '$error');
    }
  });
}
