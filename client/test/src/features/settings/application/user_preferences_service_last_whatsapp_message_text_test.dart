import 'dart:async';

import 'package:church_admin/src/core/graphql/__generated__/schema.graphql.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/users_preferences/__generated__/fragments.gql.dart';
import 'package:church_admin/src/features/bulk_actions/domain/models/person_message_fields.dart';
import 'package:church_admin/src/features/message_templates/domain/models/message_template.dart';
import 'package:church_admin/src/features/settings/application/user_preferences_service.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin/src/features/user_management/data/models/user_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../fakes/fake_box.dart';
import '../../../fakes/mock_auth_bloc.dart';
import '../../../fakes/mock_database_service.dart';
import '../../../fakes/mock_user_preferences_dao.dart';

void main() {
  late ProviderContainer container;

  TestWidgetsFlutterBinding.ensureInitialized();

  const uid = 'uid';
  final sentText =
      'اهلا ${MessageTemplate.tokenOf(PersonMessageFields.firstName)}';

  setUpAll(() {
    registerFallbackValue(Input_UsersPreferencesSetInput());
    registerFallbackValue(Input_UsersPreferencesAppendInput());
  });

  late MockUserPreferencesDAO userPreferencesDAO;
  late MockDatabaseService databaseService;
  late MockAuthBloc authBloc;

  setUp(() {
    userPreferencesDAO = MockUserPreferencesDAO();
    databaseService = MockDatabaseService();
    when(() => databaseService.userPreferences).thenReturn(userPreferencesDAO);
    authBloc = MockAuthBloc();

    container = initGlobalProviderContainer([
      authBlocProvider.overrideWithValue(authBloc),
    ]);
  });

  tearDown(resetGlobalProviderContainer);

  UserPreferencesService createUnit() => UserPreferencesService(
    box: FakeSyncKVStore(),
    databaseService: databaseService,
    authBloc: authBloc,
    loggingService: container.read(loggingServiceProvider),
  );

  void signInWith({String? lastWhatsappMessageText}) =>
      when(() => authBloc.currentUserData).thenReturn(
        User(
          uid: uid,
          name: 'name',
          email: 'email',
          preferences: UserPreferences(
            uid: uid,
            lastWhatsappMessageText: lastWhatsappMessageText,
          ),
        ),
      );

  void keepServerWritesPending() => when(
    () => userPreferencesDAO.updatePreferences(
      uid: any(named: 'uid'),
      set: any(named: 'set'),
      append: any(named: 'append'),
    ),
  ).thenAnswer((_) => Completer<Fragment_UserPreferences>().future);

  test('without a sent WhatsApp message there is no text', () {
    signInWith();

    expect(createUnit().lastWhatsappMessageText, isNull);
  });

  test('the sent WhatsApp message on the server reads back', () {
    signInWith(lastWhatsappMessageText: sentText);

    expect(createUnit().lastWhatsappMessageText, sentText);
  });

  test(
    'a newly sent WhatsApp message reads back before the server has it',
    () async {
      signInWith(lastWhatsappMessageText: 'رسالة قديمة');
      keepServerWritesPending();
      final unit = createUnit();

      await unit.setLastWhatsappMessageText(sentText);

      expect(unit.lastWhatsappMessageText, sentText);
    },
  );

  test('a sent WhatsApp message is saved to the server', () async {
    signInWith();
    keepServerWritesPending();
    final unit = createUnit();

    await unit.setLastWhatsappMessageText(sentText);
    await Future<void>.delayed(Duration.zero);

    final sentSet =
        verify(
              () => userPreferencesDAO.updatePreferences(
                uid: uid,
                set: captureAny(named: 'set'),
                append: any(named: 'append'),
              ),
            ).captured.single
            as Input_UsersPreferencesSetInput;
    expect(sentSet.lastWhatsappMessageText, sentText);
  });
}
