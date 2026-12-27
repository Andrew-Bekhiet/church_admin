import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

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
    'UserPreferencesService => themeChoice Subject: unset '
    'Scenario: read Result: system',
    () {
      expect(fixture.createUnit().themeChoice, ThemeChoice.system);
    },
  );

  test(
    'UserPreferencesService => themeChoice Subject: set every choice '
    'Scenario: queue writes Result: getter reflects queued values',
    () async {
      final unit = fixture.createUnit();

      for (final themeChoice in ThemeChoice.values) {
        await unit.setThemeChoice(themeChoice);
        expect(unit.themeChoice, themeChoice);
      }
    },
  );

  group('a theme stored before ThemeChoice existed', () {
    for (final themeChoice in ThemeChoice.values) {
      final storedDarkTheme = switch (themeChoice) {
        ThemeChoice.dark => true,
        ThemeChoice.light => false,
        ThemeChoice.system => null,
      };

      test('queued as $storedDarkTheme loads as $themeChoice', () {
        final box = FakeSyncKVStore<Object?>()
          ..put(
            'darkTheme',
            storedDarkTheme ?? const <String, bool>{'pendingNull': true},
          );

        expect(fixture.createUnit(box: box).themeChoice, themeChoice);
      });

      test('on the server as $storedDarkTheme loads as $themeChoice', () {
        when(() => fixture.authBloc.currentUserData).thenReturn(
          User(
            uid: 'uid',
            name: 'name',
            email: 'email',
            preferences: UserPreferences.fromJson({
              'uid': 'uid',
              'darkTheme': storedDarkTheme,
            }),
          ),
        );

        expect(fixture.createUnit().themeChoice, themeChoice);
      });

      test('is still written as $storedDarkTheme for $themeChoice', () async {
        final box = FakeSyncKVStore<Object?>();

        await fixture.createUnit(box: box).setThemeChoice(themeChoice);

        expect(
          box.get('darkTheme'),
          storedDarkTheme ?? const <String, bool>{'pendingNull': true},
        );
      });
    }
  });

  test(
    'UserPreferencesService => greatFeastTheme Subject: unset '
    'Scenario: read Result: defaults to true',
    () {
      expect(fixture.createUnit().greatFeastTheme, isTrue);
    },
  );

  test(
    'UserPreferencesService => greatFeastTheme Subject: set false then true '
    'Scenario: queue writes Result: getter reflects queued values',
    () async {
      final unit = fixture.createUnit();

      await unit.setGreatFeastTheme(false);
      expect(unit.greatFeastTheme, isFalse);

      await unit.setGreatFeastTheme(true);
      expect(unit.greatFeastTheme, isTrue);
    },
  );

  test(
    'UserPreferencesService => themeChoice: local system overrides server',
    () async {
      final box = FakeSyncKVStore();
      when(() => fixture.authBloc.currentUserData).thenReturn(
        const User(
          uid: 'uid',
          name: 'name',
          email: 'email',
          preferences: UserPreferences(
            uid: 'uid',
            themeChoice: ThemeChoice.dark,
          ),
        ),
      );

      final unit = fixture.createUnit(box: box);
      await unit.setThemeChoice(ThemeChoice.system);

      expect(unit.themeChoice, ThemeChoice.system);
    },
  );

  test(
    'UserPreferencesService => scalar settings are flushed to server',
    () async {
      final userPreferences =
          fixture.databaseService.userPreferences as MockUserPreferencesDAO;
      when(
        () => userPreferences.updatePreferences(
          uid: any(named: 'uid'),
          set: any(named: 'set'),
          append: any(named: 'append'),
        ),
      ).thenAnswer((_) async => null);

      final box = FakeSyncKVStore();
      when(() => fixture.authBloc.currentUserData).thenReturn(
        const User(
          uid: 'uid',
          name: 'name',
          email: 'email',
          preferences: UserPreferences(
            uid: 'uid',
            themeChoice: ThemeChoice.dark,
            greatFeastTheme: false,
            lastHomeMode: HomeMode.churchData,
          ),
        ),
      );

      final unit = fixture.createUnit(box: box);

      await unit.setThemeChoice(ThemeChoice.system);
      verify(
        () => userPreferences.updatePreferences(
          uid: 'uid',
          append: any(named: 'append'),
          set: any(
            that: isA<Input_UsersPreferencesSetInput>().having(
              (i) => i.darkTheme,
              'darkTheme',
              isNull,
            ),
            named: 'set',
          ),
        ),
      );
      await unit.setGreatFeastTheme(false);
      verify(
        () => userPreferences.updatePreferences(
          uid: 'uid',
          append: any(named: 'append'),
          set: any(
            that: isA<Input_UsersPreferencesSetInput>().having(
              (i) => i.greatFeastTheme,
              'greatFeastTheme',
              isFalse,
            ),
            named: 'set',
          ),
        ),
      );

      await unit.setLastHomeMode(HomeMode.sundaySchool);
      verify(
        () => userPreferences.updatePreferences(
          uid: 'uid',
          append: any(named: 'append'),
          set: any(
            that: isA<Input_UsersPreferencesSetInput>().having(
              (i) => i.lastHomeMode,
              'lastHomeMode',
              HomeMode.sundaySchool.name,
            ),
            named: 'set',
          ),
        ),
      );
    },
  );
}
