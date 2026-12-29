import 'dart:async';

import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/services/database_service.dart';
import 'package:church_admin/src/core/services/theming_service.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_bloc.dart';
import 'package:church_admin/src/features/settings/application/user_preferences_service.dart';
import 'package:church_admin/src/features/settings/domain/theme_choice.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin/src/features/user_management/data/models/user_preferences.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../fakes/fake_box.dart';

class _MockAuthBloc extends Mock implements AuthBloc {}

class _MockDatabaseService extends Mock implements DatabaseService {}

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(binding.platformDispatcher.clearPlatformBrightnessTestValue);

  test(
    'the app theme turns dark once a signed-in user who saved dark loads '
    'on a light phone',
    () async {
      binding.platformDispatcher.platformBrightnessTestValue = Brightness.light;
      final userDataChanges = StreamController<User?>.broadcast();
      addTearDown(userDataChanges.close);
      User? signedInUser;
      final authBloc = _MockAuthBloc();
      when(() => authBloc.currentUserData).thenAnswer((_) => signedInUser);
      when(
        () => authBloc.userDataStream,
      ).thenAnswer((_) => userDataChanges.stream);
      final themingService = ThemingService(
        userPreferencesService: UserPreferencesService(
          box: FakeSyncKVStore(),
          databaseService: _MockDatabaseService(),
          authBloc: authBloc,
          loggingService: LoggingService.I,
        ),
      );
      addTearDown(themingService.dispose);

      signedInUser = const User(
        uid: 'uid',
        name: 'name',
        email: 'email',
        preferences: UserPreferences(
          uid: 'uid',
          themeChoice: ThemeChoice.dark,
          greatFeastTheme: false,
        ),
      );
      userDataChanges.add(signedInUser);
      await pumpEventQueue();

      expect(themingService.theme.brightness, Brightness.dark);
    },
  );
}
