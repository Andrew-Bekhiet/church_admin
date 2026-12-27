import 'dart:async';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/core/providers/message_providers.dart';
import 'package:church_admin/src/core/services/current_platform_service.dart';
import 'package:church_admin/src/core/services/phone_number_service.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/services/router/viewable_object_service.dart';
import 'package:church_admin/src/core/services/theming_service.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/send_message_bulk_action.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/send_sms_message_bulk_action.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/send_whatsapp_message_bulk_action.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:church_admin/src/features/settings/application/user_preferences_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaisel/kaisel.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../fakes/fake_box.dart';
import '../../../../fakes/fake_logging_service.dart';
import '../../../../fakes/fake_persons_dao.dart';
import '../../../../fakes/mock_auth_bloc.dart';
import '../../../../fakes/mock_database_service.dart';
import '../../../../fakes/mock_image_url_cache_service.dart';
import '../../../../fakes/mock_launcher_service.dart';
import '../../../../fakes/mock_sms_composer_api.dart';
import '../../../../fakes/recording_analytics_provider.dart';
import '../../../../test_provider_scope.dart';
import '../../../../utils.dart';

class SendMessageScreenHarness {
  static const Size _phoneSize = Size(720, 1600);
  static const double _phonePixelRatio = 2;

  final MockLauncherService launcher = MockLauncherService();
  final MockSmsComposerApi smsComposer = MockSmsComposerApi();
  final FakePersonsDAO personsDAO = FakePersonsDAO();
  final RecordingAnalyticsProvider analytics = RecordingAnalyticsProvider();
  late final UserPreferencesService userPreferences;

  void install() {
    when(
      () => launcher.launchWhatsappChat(any(), text: any(named: 'text')),
    ).thenAnswer((_) async => true);
    when(
      () => launcher.launchSMSChat(any(), text: any(named: 'text')),
    ).thenAnswer((_) async => true);
    final database = MockDatabaseService();
    when(() => database.persons).thenReturn(personsDAO);

    userPreferences = UserPreferencesService(
      box: FakeSyncKVStore(),
      databaseService: database,
      authBloc: MockAuthBloc(),
      loggingService: FakeLoggingService(),
    );

    initGlobalProviderContainer([
      databaseServiceProvider.overrideWithValue(database),
      userPreferencesServiceProvider.overrideWithValue(userPreferences),
      launcherServiceProvider.overrideWithValue(launcher),
      smsComposerApiProvider.overrideWithValue(smsComposer),
      loggingServiceProvider.overrideWithValue(FakeLoggingService()),
      analyticsServiceProvider.overrideWithValue(
        AnalyticsService([analytics], FakeLoggingService()),
      ),
      imageUrlCacheServiceProvider.overrideWithValue(
        MockImageUrlCacheService(),
      ),
      viewableObjectServiceProvider.overrideWith(
        (_) => ViewableObjectService(
          router: KaiselRouter<AppRoute>(initial: const HomeScreenRoute()),
        ),
      ),
    ]);
    addTearDown(defaultTearDown);
  }

  SendWhatsappMessageBulkAction whatsappActionOn(
    CurrentPlatformService platform,
  ) => SendWhatsappMessageBulkAction(
    launcherService: launcher,
    phoneNumberService: const PhoneNumberService(),
    smsComposerApi: smsComposer,
    platform: platform,
  );

  SendSmsMessageBulkAction smsActionOn(CurrentPlatformService platform) =>
      SendSmsMessageBulkAction(
        launcherService: launcher,
        phoneNumberService: const PhoneNumberService(),
        smsComposerApi: smsComposer,
        platform: platform,
      );

  Future<void> open(
    WidgetTester tester, {
    required Set<Person> persons,
    SendMessageBulkAction? action,
  }) async {
    final openedAction =
        action ?? whatsappActionOn(const CurrentPlatformService());
    tester.view
      ..physicalSize = _phoneSize
      ..devicePixelRatio = _phonePixelRatio;
    addTearDown(tester.view.reset);

    final routerConfig = KaiselRouterConfig<AppRoute>(
      initial: const HomeScreenRoute(),
      builder: (context, route) => switch (route) {
        HomeScreenRoute() => Scaffold(
          body: FilledButton(
            key: SendMessageScreenHarnessKeys.runAction,
            onPressed: () => unawaited(
              openedAction.run(context, persons),
            ),
            child: const Text('run'),
          ),
        ),
        ViewPersonRoute(:final id) => Scaffold(
          key: SendMessageScreenHarnessKeys.personPageFor(id),
        ),
        _ => Scaffold(key: SendMessageScreenHarnessKeys.pageFor(route)),
      },
    );
    addTearDown(routerConfig.dispose);

    await tester.pumpWidget(
      TestProviderScope(
        child: TranslationProvider(
          child: MaterialApp.router(
            routerConfig: routerConfig,
            locale: const Locale('ar', 'EG'),
            supportedLocales: const [Locale('ar', 'EG')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            theme: ThemingService.getDefault(
              isDark: false,
              greatFeastTheme: false,
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(SendMessageScreenHarnessKeys.runAction));
    await tester.pumpAndSettle();
  }

  void leaveApp(WidgetTester tester) => tester.binding
    ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
    ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
    ..handleAppLifecycleStateChanged(AppLifecycleState.paused);

  void returnToApp(WidgetTester tester) => tester.binding
    ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
    ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
    ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
}

abstract final class SendMessageScreenHarnessKeys extends WidgetKeys {
  static const Key runAction = ValueKey((
    SendMessageScreenHarnessKeys,
    #runAction,
  ));

  static Key pageFor(AppRoute route) =>
      ValueKey((SendMessageScreenHarnessKeys, #pageFor, route));

  static Key personPageFor(String personId) =>
      ValueKey((SendMessageScreenHarnessKeys, #personPageFor, personId));
}
