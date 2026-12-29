import 'dart:async';

import 'package:church_admin/src/core/graphql/__generated__/schema.graphql.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/users_preferences/__generated__/fragments.gql.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/advanced_search/application/advanced_queries_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/order_by.dart';
import 'package:church_admin/src/features/settings/domain/order_by_preference_key.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin/src/features/user_management/data/models/user_preferences.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:uuid/uuid.dart' show UuidValue;

import '../../../fakes/fake_box.dart';
import '../../../fakes/mock_user_preferences_dao.dart';
import '../support/user_preferences_service_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    registerFallbackValue(Input_UsersPreferencesSetInput());
    registerFallbackValue(Input_UsersPreferencesAppendInput());
  });

  final fixture = UserPreferencesServiceFixture();

  setUp(fixture.setUp);

  tearDown(resetGlobalProviderContainer);

  test(
    'a sort the server acknowledged reads back before the signed-in '
    "user's preferences catch up",
    () async {
      final personType = AdvancedQueriesMetadata().allQueryables.firstWhere(
        (q) => q.name == 'Person',
      );
      final key = OrderByPreferenceKey(type: personType);
      final sort = [
        OrderBy(
          field: personType.fieldsMetadataByName['name']!,
          value: OrderByValue.desc,
        ),
      ];
      const uid = '6f1c1b6e-0d9a-4c1e-9b1a-3c2d4e5f6a7b';
      final dao =
          fixture.databaseService.userPreferences as MockUserPreferencesDAO;
      when(
        () => dao.updatePreferences(
          uid: any(named: 'uid'),
          set: any(named: 'set'),
          append: any(named: 'append'),
        ),
      ).thenAnswer(
        (_) async => Fragment_UserPreferences(
          uid: UuidValue.fromString(uid),
          orderByPreferences: {
            key.storageKey: [for (final orderBy in sort) orderBy.toJson()],
          },
          secondLinePreferences: const {},
          greatFeastTheme: true,
          updatedAt: DateTime.utc(2026, 10, 21, 10),
        ),
      );
      when(() => fixture.authBloc.currentUserData).thenReturn(
        const User(
          uid: uid,
          name: 'name',
          email: 'email',
          preferences: UserPreferences(uid: uid),
        ),
      );
      final unit = fixture.createUnit();

      await unit.setLastOrderByFor(key, sort);
      await Future<void>.delayed(Duration.zero);

      expect(unit.getLastOrderByFor(key), sort);
    },
  );

  test(
    'a sort whose acknowledgment arrives after a newer one still reads back',
    () async {
      final personType = AdvancedQueriesMetadata().allQueryables.firstWhere(
        (q) => q.name == 'Person',
      );
      final nameField = personType.fieldsMetadataByName['name']!;
      final firstKey = OrderByPreferenceKey(type: personType);
      final secondKey = OrderByPreferenceKey(
        type: personType,
        inServiceContext: true,
      );
      final firstSort = [OrderBy(field: nameField)];
      final secondSort = [
        OrderBy(field: nameField, value: OrderByValue.desc),
      ];
      const uid = '6f1c1b6e-0d9a-4c1e-9b1a-3c2d4e5f6a7b';
      final firstFlushedAt = DateTime.utc(2026, 10, 21, 10);
      final secondFlushedAt = firstFlushedAt.add(const Duration(seconds: 1));
      Fragment_UserPreferences acknowledgment(
        Map<OrderByPreferenceKey, List<OrderBy>> sorts,
        DateTime updatedAt,
      ) => Fragment_UserPreferences(
        uid: UuidValue.fromString(uid),
        orderByPreferences: {
          for (final MapEntry(:key, :value) in sorts.entries)
            key.storageKey: [for (final orderBy in value) orderBy.toJson()],
        },
        secondLinePreferences: const {},
        greatFeastTheme: true,
        updatedAt: updatedAt,
      );
      final firstFlush = Completer<Fragment_UserPreferences>();
      final secondFlush = Completer<Fragment_UserPreferences>();
      final replies = [firstFlush, secondFlush].iterator;
      final dao =
          fixture.databaseService.userPreferences as MockUserPreferencesDAO;
      when(
        () => dao.updatePreferences(
          uid: any(named: 'uid'),
          set: any(named: 'set'),
          append: any(named: 'append'),
        ),
      ).thenAnswer((_) {
        replies.moveNext();

        return replies.current.future;
      });
      when(() => fixture.authBloc.currentUserData).thenReturn(
        const User(
          uid: uid,
          name: 'name',
          email: 'email',
          preferences: UserPreferences(uid: uid),
        ),
      );
      final unit = fixture.createUnit();

      await unit.setLastOrderByFor(firstKey, firstSort);
      await unit.setLastOrderByFor(secondKey, secondSort);
      secondFlush.complete(
        acknowledgment({
          firstKey: firstSort,
          secondKey: secondSort,
        }, secondFlushedAt),
      );
      await Future<void>.delayed(Duration.zero);
      firstFlush.complete(
        acknowledgment({firstKey: firstSort}, firstFlushedAt),
      );
      await Future<void>.delayed(Duration.zero);

      expect(unit.getLastOrderByFor(secondKey), secondSort);
    },
  );

  group('second line field', () {
    final personType = AdvancedQueriesMetadata().allQueryables.firstWhere(
      (q) => q.name == 'Person',
    );
    final key = OrderByPreferenceKey(type: personType);
    final field = personType.fieldsMetadataByName['name']!;

    void signInWith({Json secondLinePreferences = const {}}) {
      when(() => fixture.authBloc.currentUserData).thenReturn(
        User(
          uid: 'uid',
          name: 'name',
          email: 'email',
          preferences: UserPreferences(
            uid: 'uid',
            secondLinePreferences: secondLinePreferences,
          ),
        ),
      );
    }

    MockUserPreferencesDAO acceptWrites() {
      final dao =
          fixture.databaseService.userPreferences as MockUserPreferencesDAO;
      when(
        () => dao.updatePreferences(
          uid: any(named: 'uid'),
          set: any(named: 'set'),
          append: any(named: 'append'),
        ),
      ).thenAnswer((_) async => null);

      return dao;
    }

    test('a chosen second line field reads back', () async {
      final unit = fixture.createUnit();

      await unit.setLastSecondLineFieldFor(key, field);

      expect(unit.getLastSecondLineFieldFor(key), field);
    });

    test('clearing the second line field reads back as no choice', () async {
      signInWith(secondLinePreferences: {key.storageKey: field.toJson()});
      final unit = fixture.createUnit();

      await unit.setLastSecondLineFieldFor(key, null);

      expect(unit.getLastSecondLineFieldFor(key), isNull);
    });

    test('a malformed stored second line reads as no choice', () {
      signInWith(secondLinePreferences: {key.storageKey: 'garbage'});

      expect(fixture.createUnit().getLastSecondLineFieldFor(key), isNull);
    });

    test(
      'a second line field is sent to the server and no longer pending',
      () async {
        final dao = acceptWrites();
        signInWith();
        final box = FakeSyncKVStore();
        final unit = fixture.createUnit(box: box);

        await unit.setLastSecondLineFieldFor(key, field);
        await Future<void>.delayed(Duration.zero);

        final append =
            verify(
                  () => dao.updatePreferences(
                    uid: 'uid',
                    set: any(named: 'set'),
                    append: captureAny(named: 'append'),
                  ),
                ).captured.single
                as Input_UsersPreferencesAppendInput;
        expect(append.secondLinePreferences, {key.storageKey: field.toJson()});
        expect(box.toMap(), isEmpty);
      },
    );
  });
}
