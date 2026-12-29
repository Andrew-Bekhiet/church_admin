import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/models/platform_value.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/services/current_platform_service.dart';
import 'package:church_admin/src/core/widgets/app_switcher_privacy_cover.dart';
import 'package:church_admin/src/features/local_auth/application/local_auth_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../test_provider_scope.dart';

void main() {
  const appContent = 'Private member details';
  const appContentKey = ValueKey(#appContent);
  final backgroundStates = ValueVariant({
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
  });

  Future<void> pumpAppOn(
    WidgetTester tester,
    PlatformValue platform, {
    bool isAuthenticationInProgress = false,
  }) async {
    final mockLocalAuthService = _MockLocalAuthService();
    when(
      () => mockLocalAuthService.isAuthenticationInProgress,
    ).thenReturn(isAuthenticationInProgress);

    initGlobalProviderContainer([
      currentPlatformServiceProvider.overrideWithValue(
        CurrentPlatformService(platform),
      ),
      localAuthServiceProvider.overrideWithValue(mockLocalAuthService),
    ]);
    addTearDown(resetGlobalProviderContainer);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);

    await tester.pumpWidget(
      TestProviderScope(
        child: TranslationProvider(
          child: const MaterialApp(
            home: AppSwitcherPrivacyCover(
              child: Scaffold(
                body: Center(child: Text(appContent, key: appContentKey)),
              ),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets(
    'the app content is visible while the app is in the foreground on iOS',
    (tester) async {
      await pumpAppOn(tester, PlatformValue.ios);

      expect(find.byKey(appContentKey).hitTestable(), findsOneWidget);
      expect(find.byKey(AppSwitcherPrivacyCoverKeys.cover), findsNothing);
    },
  );

  testWidgets(
    'leaving the app on iOS hides its content behind the church logo',
    (tester) async {
      await pumpAppOn(tester, PlatformValue.ios);

      tester.binding.handleAppLifecycleStateChanged(
        backgroundStates.currentValue ?? fail('Missing lifecycle state'),
      );
      await tester.pump();

      expect(find.byKey(appContentKey).hitTestable(), findsNothing);
      expect(
        find.descendant(
          of: find.byKey(AppSwitcherPrivacyCoverKeys.cover),
          matching: find.image(const AssetImage('assets/logo.png')),
        ),
        findsOneWidget,
      );
    },
    variant: backgroundStates,
  );

  testWidgets(
    'returning to the app on iOS reveals its content again',
    (tester) async {
      await pumpAppOn(tester, PlatformValue.ios);

      tester.binding
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
        ..handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump();

      tester.binding
        ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();

      expect(find.byKey(appContentKey).hitTestable(), findsOneWidget);
      expect(find.byKey(AppSwitcherPrivacyCoverKeys.cover), findsNothing);
    },
  );

  testWidgets(
    'leaving the app on Android keeps its content as it is',
    (tester) async {
      await pumpAppOn(tester, PlatformValue.android);

      tester.binding.handleAppLifecycleStateChanged(
        backgroundStates.currentValue ?? fail('Missing lifecycle state'),
      );
      await tester.pump();

      expect(find.byKey(appContentKey).hitTestable(), findsOneWidget);
      expect(find.byKey(AppSwitcherPrivacyCoverKeys.cover), findsNothing);
    },
    variant: backgroundStates,
  );

  testWidgets(
    "Doesn't show if biometrics authentication is in progress",
    (tester) async {
      await pumpAppOn(
        tester,
        PlatformValue.ios,
        isAuthenticationInProgress: true,
      );

      tester.binding.handleAppLifecycleStateChanged(
        backgroundStates.currentValue ?? fail('Missing lifecycle state'),
      );
      await tester.pump();

      expect(find.byKey(appContentKey).hitTestable(), findsOneWidget);
      expect(find.byKey(AppSwitcherPrivacyCoverKeys.cover), findsNothing);
    },
    variant: backgroundStates,
  );
}

class _MockLocalAuthService extends Mock implements LocalAuthService {}
