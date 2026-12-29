import 'dart:async';

import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/users_dao.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_state.dart';
import 'package:church_admin/src/features/auth/data/repos/auth_repository.dart';
import 'package:church_admin/src/features/auth/domain/models/auth_user.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/i_image.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/viewable_object_app_bar.dart';
import 'package:church_admin/src/features/settings/domain/theme_choice.dart';
import 'package:church_admin/src/features/user_management/data/models/permissions_set.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../fakes/mock_auth_bloc.dart';
import '../../../../fakes/mock_database_service.dart';
import '../../../../fakes/mock_image_url_cache_service.dart';
import '../../../../fakes/mock_user_preferences_service.dart';
import '../../../../fakes/mock_viewable_object_service.dart';
import '../../../../material_ui_test_app.dart';
import '../../../../shown_texts.dart';
import '../../../../utils.dart';

class _MockUsersDAO extends Mock implements UsersDAO {}

class _MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  setUpAll(() => registerFallbackValue(const User(uid: '', name: '')));
  tearDown(defaultTearDown);

  testWidgets('a signed-in user whose data has not arrived yet still gets '
      'their account', (tester) async {
    const me = User(
      uid: 'my-id',
      name: 'خادم',
      email: 'me@example.com',
      permissions: PermissionsSet.fromSet({UserPermission.approved}),
    );
    final authBloc = MockAuthBloc();
    when(() => authBloc.state).thenReturn(
      AuthAuthenticated(
        authUser: AuthUser(
          uid: 'auth-id',
          email: 'me@example.com',
          emailVerified: true,
          idToken: 'token',
          claims: {AuthUser.hasuraUserIdKey: me.uid},
        ),
      ),
    );
    when(() => authBloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => authBloc.currentUserData).thenReturn(null);
    final myData = StreamController<User?>()..add(me);
    addTearDown(myData.close);
    final users = _MockUsersDAO();
    when(
      () => users.streamSingleById(id: me.uid, fullData: true),
    ).thenAnswer((_) => myData.stream);
    final database = MockDatabaseService();
    when(() => database.users).thenReturn(users);
    final preferences = MockUserPreferencesService();
    when(() => preferences.themeChoice).thenReturn(ThemeChoice.light);
    when(() => preferences.greatFeastTheme).thenReturn(false);
    final viewableObjects = MockViewableObjectService();
    when(
      () => viewableObjects.getDefaultIconFor<IImage>(any()),
    ).thenReturn(Symbols.person);
    initGlobalProviderContainer([
      viewableObjectServiceProvider.overrideWithValue(viewableObjects),
      authBlocProvider.overrideWithValue(authBloc),
      authRepositoryProvider.overrideWithValue(_MockAuthRepository()),
      databaseServiceProvider.overrideWithValue(database),
      userPreferencesServiceProvider.overrideWithValue(preferences),
      imageUrlCacheServiceProvider.overrideWithValue(
        MockImageUrlCacheService(),
      ),
    ]);

    await tester.pumpWidget(
      MaterialUiTestApp.withThemeAndLocale(
        child: Builder(builder: const MyAccountRoute().build),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      tester.textsIn(find.byType(ViewableObjectAppBar)),
      contains(me.name),
    );
  });
}
