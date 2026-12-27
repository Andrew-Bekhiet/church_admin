import 'dart:async';

import 'package:church_admin/main.dart' as app;
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/repos/sync_kv_store.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_bloc.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_event.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_state.dart';
import 'package:church_admin/src/features/auth/data/repos/auth_storage.dart';
import 'package:church_admin/src/features/auth/domain/models/sign_out_source.dart';
import 'package:church_admin/src/features/auth/presentation/screens/login_screen.dart';
import 'package:church_admin/src/features/auth/presentation/widgets/invitation_code_form.dart';
import 'package:church_admin/src/features/home/domain/models/home_tab.dart';
import 'package:church_admin/src/features/home/presentation/widgets/home_bottom_navbar.dart';
import 'package:church_admin/src/features/home/presentation/widgets/home_drawer.dart';
import 'package:church_admin/src/features/home/presentation/widgets/home_mode_cards.dart';
import 'package:church_admin/src/features/local_auth/presentation/screens/biometrics_auth_screen.dart';
import 'package:church_admin/src/features/update_user_data/presentation/screens/update_user_spirit_data_screen.dart';
import 'package:church_admin/src/features/user_management/domain/models/home_mode.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:patrol/patrol.dart';

import 'e2e_backend.dart';
import 'e2e_widget_tester.dart';

abstract final class E2eApp {
  static final List<Object> uncaughtAppErrors = [];
  static final Finder loginButton = find.byKey(
    LoginScreenKeys.loginSignupButtonKey,
  );
  static final Finder homeScreen = find.byKey(
    HomeModeCardsKeys.modeKeyFor(HomeMode.churchData),
  );
  static const _maxUnlocksWhileLeaving = 3;
  static const _launchTimeout = Duration(minutes: 2);
  static const _returnHomeTimeout = Duration(minutes: 1);

  static final Finder lockPasswordField = find.byKey(
    BiometricsAuthScreenKeys.passwordFieldKey,
  );

  static ErrorWidgetBuilder? _testErrorWidgetBuilder;

  static Future<void> launchSignedOut(PatrolIntegrationTester $) async {
    _testErrorWidgetBuilder = ErrorWidget.builder;
    WidgetController.hitTestWarningShouldBeFatal = true;
    await _runMainDismissingPermissionDialog($);

    if (AuthBloc.I.state is! AuthUnauthenticated) {
      AuthBloc.I.add(const SignOut(SignOutSource.signOutButton));
    }

    await $.tester.waitFor(loginButton, timeout: const Duration(minutes: 1));
  }

  /// The closest a single test gets to a process restart: the widget tree and
  /// every provider-held service are dropped and `main` runs again, so the
  /// relaunched app reads its state back from local storage and the backend.
  /// The top-level `$appRouter` survives and still listens to the dropped
  /// services, so it no longer redirects on sign-in or sign-out.
  static Future<void> relaunch(
    PatrolIntegrationTester $, {
    String password = E2eBackend.password,
  }) async {
    await $.tester.pumpWidget(const SizedBox.shrink());
    await SyncKVStore.flushAll();
    // The analyzer only treats test/ and integration_test/ as test code.
    // ignore: invalid_use_of_visible_for_testing_member
    resetGlobalProviderContainer();
    await _runMainDismissingPermissionDialog($);
    await enterHome($.tester, password);
  }

  // Starts the app without awaiting it: `flutter_local_notifications` asks
  // for notification permission during initialization and waits for an
  // answer, so the native dialog has to be dismissed while `main` is running.
  // On a fresh install the dialog can take longer than any fixed wait to
  // appear, so it is looked for until `main` returns.
  static Future<void> _runMainDismissingPermissionDialog(
    PatrolIntegrationTester $,
  ) async {
    final launching =
        runZonedGuarded(app.main, _recordUncaughtAppError) ?? Future.value();
    var launched = false;
    launching.whenComplete(() => launched = true).ignore();
    final launchStopwatch = Stopwatch()..start();

    while (!launched) {
      if (launchStopwatch.elapsed > _launchTimeout) {
        throw TestFailure('The app did not finish starting in $_launchTimeout');
      }
      if (await $.platform.mobile.isPermissionDialogVisible(
        timeout: const Duration(seconds: 2),
      )) {
        await $.platform.mobile.denyPermission();
      }
    }
  }

  static Future<void> signIn(
    WidgetTester tester, {
    required String email,
    required String password,
  }) async {
    await tester.typeInto(find.byKey(LoginScreenKeys.emailFieldKey), email);
    await tester.typeInto(
      find.byKey(LoginScreenKeys.passwordFieldKey),
      password,
    );
    await tester.tapOn(loginButton);
    await tester.waitForAbsent(loginButton);
  }

  /// Signs in an approved user, such as one from `E2eUsers.createApprovedUser`,
  /// filling the spiritual data in only when the app asks for it.
  static Future<void> signInToHome(
    WidgetTester tester, {
    required String email,
    String password = E2eBackend.password,
  }) async {
    final spiritDataSaveButton = find.byKey(
      UpdateUserSpiritDataScreenKeys.saveButton,
    );

    await signIn(tester, email: email, password: password);
    await tester.waitFor(
      find.byElementPredicate(
        (element) =>
            lockPasswordField.evaluate().contains(element) ||
            spiritDataSaveButton.evaluate().contains(element),
      ),
    );

    if (spiritDataSaveButton.evaluate().isNotEmpty) {
      await completeSpiritualData(tester);
    }

    await enterHome(tester, password);
  }

  static Future<void> signUp(
    WidgetTester tester, {
    required String email,
    required String password,
  }) async {
    await tester.tapOn(find.byKey(LoginScreenKeys.switchLoginSignupButtonKey));
    await tester.typeInto(find.byKey(LoginScreenKeys.emailFieldKey), email);
    await tester.typeInto(
      find.byKey(LoginScreenKeys.passwordFieldKey),
      password,
    );
    await tester.typeInto(
      find.byKey(LoginScreenKeys.passwordConfirmationFieldKey),
      password,
    );
    await tester.tapOn(loginButton);
    await tester.waitForAbsent(loginButton);
  }

  static Future<void> applyInvitationCode(
    WidgetTester tester,
    String code,
  ) async {
    await tester.typeInto(find.byKey(InvitationCodeFormKeys.codeField), code);
    await tester.tapOn(find.byKey(InvitationCodeFormKeys.applyButton));
    await tester.waitForAbsent(find.byKey(InvitationCodeFormKeys.codeField));
  }

  static Future<void> completeSpiritualData(WidgetTester tester) async {
    final saveButton = find.byKey(UpdateUserSpiritDataScreenKeys.saveButton);
    final datePicker = find.byType(DatePickerDialog);
    await tester.waitFor(saveButton);

    for (final field in [
      UpdateUserSpiritDataScreenKeys.lastCommunionField,
      UpdateUserSpiritDataScreenKeys.lastConfessionField,
    ]) {
      await tester.tapOn(find.byKey(field));
      await tester.tapOn(
        find.descendant(of: datePicker, matching: find.byType(TextButton)).last,
      );
      await tester.waitForAbsent(datePicker);
    }

    await tester.tapOn(saveButton);
    await tester.waitForAbsent(saveButton);
  }

  static Future<void> unlock(WidgetTester tester, String password) async {
    await _waitForStoredPasswordHash(tester);
    await tester.typeInto(lockPasswordField, password);
    await tester.tapOn(find.byKey(BiometricsAuthScreenKeys.submitButtonKey));
    await tester.waitForAbsent(lockPasswordField);
  }

  // Sign-in shows the lock screen before it has stored the password hash
  // the lock screen checks against, and a password submitted in between is
  // rejected as wrong. A person cannot type that fast; the test can.
  static Future<void> _waitForStoredPasswordHash(WidgetTester tester) async {
    final stopwatch = Stopwatch()..start();

    while (await AuthStorage.I.getPasswordHash() == null) {
      if (stopwatch.elapsed > E2eWidgetTester.defaultTimeout) {
        throw tester.failureShowingScreen(
          'Sign-in did not store the password hash the lock screen checks',
        );
      }
      await tester.pump(E2eWidgetTester.pollInterval);
    }
  }

  static Future<void> enterHome(WidgetTester tester, String password) async {
    await unlock(tester, password);
    await tester.waitFor(homeScreen);
  }

  static Future<void> openDrawerItem(WidgetTester tester, Key item) async {
    await tester.waitFor(homeScreen);
    tester
        .stateList<ScaffoldState>(find.byType(Scaffold))
        .firstWhere((scaffold) => scaffold.hasDrawer)
        .openDrawer();
    await tester.tapOn(find.byKey(item));
  }

  static Future<void> openHomeTab(
    WidgetTester tester, {
    required HomeMode mode,
    required HomeTab tab,
  }) async {
    await tester.tapOn(find.byKey(HomeModeCardsKeys.modeKeyFor(mode)));
    await tester.tapOn(find.byKey(HomeBottomNavBarKeys.destinationFor(tab)));
  }

  static Future<void> signOut(
    WidgetTester tester, {
    String password = E2eBackend.password,
  }) async {
    await returnHome(tester, password: password);
    await openDrawerItem(tester, HomeDrawerKeys.signOut);
    await tester.waitFor(loginButton);
  }

  /// Pops one screen at a time, waiting for each popped screen to leave the
  /// tree before looking again, so a screen still running its exit transition
  /// is never mistaken for one that is still open.
  static Future<void> returnHome(
    WidgetTester tester, {
    required String password,
  }) async {
    final backButton = find.byType(BackButton);
    final summaryTabKey = HomeBottomNavBarKeys.destinationFor(HomeTab.summary);
    final summaryTab = find.byKey(summaryTabKey);
    final stopwatch = Stopwatch()..start();
    var unlocks = 0;
    bool isHomeSettled() =>
        homeScreen.hitTestable().evaluate().isNotEmpty &&
        backButton.evaluate().isEmpty;
    bool isSummaryTabSelected() {
      final navigationBar = tester.widget<NavigationBar>(
        find.ancestor(of: summaryTab, matching: find.byType(NavigationBar)),
      );

      return navigationBar.destinations[navigationBar.selectedIndex].key ==
          summaryTabKey;
    }

    while (!isHomeSettled()) {
      if (stopwatch.elapsed > _returnHomeTimeout) {
        throw tester.failureShowingScreen(
          'Did not get back to the home screen in $_returnHomeTimeout',
        );
      }
      if (lockPasswordField.evaluate().isNotEmpty) {
        if (++unlocks > _maxUnlocksWhileLeaving) {
          throw TestFailure(
            'The lock screen kept coming back while returning home (ENG-95)',
          );
        }
        await unlock(tester, password);
        continue;
      }
      if (backButton.hitTestable().evaluate().firstOrNull
          case final tappableBackButton?) {
        final poppedBackButton = find.byElementPredicate(
          (element) => identical(element, tappableBackButton),
        );
        await tester.tap(poppedBackButton);
        await tester.waitForAbsent(poppedBackButton);
        continue;
      }
      if (summaryTab.hitTestable().evaluate().isNotEmpty &&
          !isSummaryTabSelected()) {
        await tester.tap(summaryTab.hitTestable());
        await tester.waitUntil(
          isSummaryTabSelected,
          waitingFor: 'the summary tab to be selected',
        );
        continue;
      }
      await tester.pump(E2eWidgetTester.pollInterval);
    }
  }

  /// Unmounts the app inside the test body so errors thrown while it tears
  /// down are recorded here rather than failing the test after it passed.
  static Future<void> finish(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());

    if (tester.takeException() case final Object teardownError) {
      uncaughtAppErrors.add(teardownError);
      debugPrint('E2E app error during teardown: $teardownError');
    }

    ErrorWidget.builder =
        _testErrorWidgetBuilder ??
        (throw StateError('finish runs only after a launch'));
    expect(uncaughtAppErrors, isEmpty);
  }

  static void _recordUncaughtAppError(Object error, StackTrace stackTrace) {
    uncaughtAppErrors.add(error);
    debugPrint('E2E uncaught app error: $error\n$stackTrace');
  }
}
