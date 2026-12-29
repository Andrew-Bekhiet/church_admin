import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/core/services/encryption/encryption_service.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_bloc.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_state.dart';
import 'package:church_admin/src/features/auth/data/repos/auth_repository.dart';
import 'package:church_admin/src/features/auth/data/repos/auth_storage.dart';
import 'package:church_admin/src/features/auth/domain/models/auth_user.dart';
import 'package:church_admin/src/features/auth/presentation/widgets/password_form_field.dart';
import 'package:church_admin/src/features/local_auth/application/local_auth_service.dart';
import 'package:church_admin/src/features/local_auth/presentation/screens/biometrics_auth_screen.dart';
import 'package:device_info_plus_platform_interface/device_info_plus_platform_interface.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:mocktail/mocktail.dart' as mocktail;
import 'package:spot/spot.dart';

import '../../../../fakes/fake_device_info.dart';
import '../../../../material_ui_test_app.dart';
import '../../../../shown_texts.dart';
import '../../../../utils.dart';
import 'biometrics_auth_screen_test.mocks.dart';

const testPassword = r'password\1234';
const email = 'email';
const AuthUser _fakeUser = AuthUser(
  uid: 'uid',
  email: email,
  emailVerified: true,
  idToken: 'idToken',
);

late ProviderContainer container;

@GenerateNiceMocks([
  MockSpec<AuthBloc>(),
  MockSpec<LocalAuthService>(),
])
void main() {
  final authVariant = AuthenticationVariant();

  setUp(_setUp);

  tearDown(defaultTearDown);

  Future<void> pumpLockScreen(
    WidgetTester tester, {
    Widget screen = const BiometricsAuthScreen(),
    Widget Function({required Widget child}) app = MaterialUiTestApp.new,
  }) async {
    tester.view
      ..physicalSize = const Size(390, 1200)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(app(child: screen));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'the lock screen offers password entry, and biometrics unless the variant is password only',
    (tester) async {
      await pumpLockScreen(tester);

      spotKey(BiometricsAuthScreenKeys.passwordFieldKey)
          .spot<PasswordFormField>()
          .existsOnce();
      spotKey(BiometricsAuthScreenKeys.submitButtonKey).existsOnce();
      spotKey(BiometricsAuthScreenKeys.biometricsButtonKey)
          .spotFinder(find.bySubtype<FilledButton>())
          .existsExactlyNTimes(
            authVariant.currentValue == AuthenticationVariantEnum.password
                ? 0
                : 1,
          );
    },
    variant: authVariant,
  );

  testWidgets('a wrong password is reported in a dialog, not inline', (
    tester,
  ) async {
    AuthenticationVariant.initProviders(AuthenticationVariantEnum.password);
    await pumpLockScreen(tester);

    await act.enterText(
      spotKey(BiometricsAuthScreenKeys.passwordFieldKey),
      'wrong password',
    );
    await act.tap(spotKey(BiometricsAuthScreenKeys.submitButtonKey));
    await tester.pumpAndSettle();

    spot<AlertDialog>().spotText('كلمة سر خاطئة!').existsOnce();
    expect(
      tester.textIn(find.byKey(BiometricsAuthScreenKeys.wrongPasswordTitle)),
      'كلمة سر خاطئة!',
    );
  });

  testWidgets(
    'a password check that cannot complete shows inline feedback until the '
    'user retries',
    (tester) async {
      AuthenticationVariant.initProviders(AuthenticationVariantEnum.password);
      mocktail
          .when(container.read(authStorageProvider).getPasswordHash)
          .thenThrow(Exception('storage unavailable'));
      await pumpLockScreen(tester);

      await act.enterText(
        spotKey(BiometricsAuthScreenKeys.passwordFieldKey),
        testPassword,
      );
      await act.tap(spotKey(BiometricsAuthScreenKeys.submitButtonKey));
      await tester.pumpAndSettle();

      spotKey(
        BiometricsAuthScreenKeys.passwordFieldKey,
      ).spotText('تعذر التحقق، حاول مرة أخرى').existsOnce();

      await act.enterText(
        spotKey(BiometricsAuthScreenKeys.passwordFieldKey),
        'another attempt',
      );

      expect(
        tester.errorIn(find.byKey(BiometricsAuthScreenKeys.passwordFieldKey)),
        isNull,
      );
    },
  );

  testWidgets('a pending biometric prompt disables retry until it finishes', (
    tester,
  ) async {
    AuthenticationVariant.initProviders(AuthenticationVariantEnum.biometrics);
    final authCompleter = Completer<bool>();
    when(
      container.read(localAuthServiceProvider).authenticate(),
    ).thenAnswer((_) async => authCompleter.future);

    await pumpLockScreen(tester);

    final biometricsButton = find.byKey(
      BiometricsAuthScreenKeys.biometricsButtonKey,
    );
    expect(tester.widget<FilledButton>(biometricsButton).onPressed, isNull);

    authCompleter.complete(false);
    await tester.pumpAndSettle();

    expect(tester.widget<FilledButton>(biometricsButton).onPressed, isNotNull);
  });

  testWidgets('the wrong password dialog is visible above an auth overlay', (
    tester,
  ) async {
    AuthenticationVariant.initProviders(AuthenticationVariantEnum.password);
    final overlayController = OverlayPortalController();

    await pumpLockScreen(
      tester,
      screen: OverlayPortal(
        controller: overlayController,
        overlayChildBuilder: (context) => const BiometricsAuthScreen(),
        child: const Scaffold(),
      ),
      app: MaterialUiTestApp.withThemeAndLocale,
    );
    overlayController.show();
    await tester.pumpAndSettle();

    await act.enterText(
      spotKey(BiometricsAuthScreenKeys.passwordFieldKey),
      'wrong password',
    );
    await act.tap(spotKey(BiometricsAuthScreenKeys.submitButtonKey));
    await tester.pumpAndSettle();

    final title = find.byKey(BiometricsAuthScreenKeys.wrongPasswordTitle);
    expect(title.hitTestable(), findsOneWidget);
    expect(tester.textIn(title), 'كلمة سر خاطئة!');
    expect(
      Directionality.of(tester.element(title)),
      TextDirection.rtl,
    );
  });
}

class AuthenticationVariant extends ValueVariant<AuthenticationVariantEnum> {
  static void initProviders(AuthenticationVariantEnum value) {
    container = initGlobalProviderContainer([
      _setUpAuthBloc(),
      _setUpLocalAuthService(value),
      _setUpAuthRepository(),
      _setUpAuthStorage(),
      encryptionServiceProvider.overrideWithValue(_PasswordEncryptionService()),
    ]);
  }

  static Override _setUpAuthBloc() {
    final mock = MockAuthBloc();

    when(mock.currentUser).thenReturn(_fakeUser);

    return authBlocProvider.overrideWithValue(mock);
  }

  static Override _setUpLocalAuthService(AuthenticationVariantEnum value) {
    final mockLocalAuthService = MockLocalAuthService();

    when(
      mockLocalAuthService.canCheckBiometrics(),
    ).thenAnswer((_) async => value == AuthenticationVariantEnum.biometrics);
    when(mockLocalAuthService.authenticate()).thenAnswer((_) async => true);

    return localAuthServiceProvider.overrideWithValue(mockLocalAuthService);
  }

  static Override _setUpAuthRepository() {
    final authRepository = _AuthRepositoryMock();
    mocktail.when(() => authRepository.currentUserEmail).thenReturn(email);

    return authRepositoryProvider.overrideWithValue(authRepository);
  }

  static Override _setUpAuthStorage() {
    final authStorage = _AuthStorageMock();
    mocktail
        .when(authStorage.getPasswordHash)
        .thenAnswer((_) async => '$testPassword:$email');

    return authStorageProvider.overrideWithValue(authStorage);
  }

  AuthenticationVariant() : super(AuthenticationVariantEnum.values.toSet());

  @override
  Future<AuthenticationVariantEnum> setUp(
    AuthenticationVariantEnum value,
  ) async {
    await super.setUp(value);

    initProviders(value);

    return value;
  }
}

class _PasswordEncryptionService extends EncryptionService {
  _PasswordEncryptionService()
    : super(secureStorage: const FlutterSecureStorage());

  @override
  Future<Uint8List> deriveKey({
    required String password,
    required String salt,
  }) async => Uint8List.fromList(utf8.encode('$password:$salt'));

  @override
  Future<bool> verifyPassword({
    required String passwordToVerify,
    required Uint8List keyBytes,
    required String? storedPasswordHash,
  }) async => storedPasswordHash == utf8.decode(keyBytes);
}

class _AuthRepositoryMock extends mocktail.Mock implements AuthRepository {}

class _AuthStorageMock extends mocktail.Mock implements AuthStorage {}

enum AuthenticationVariantEnum { password, biometrics }

void _setUp() {
  provideDummy<AuthState>(const AuthUnauthenticated());

  _setUpDeviceInfo();
}

void _setUpDeviceInfo() {
  DeviceInfoPlatform.instance = FakeDeviceInfoPlatform();
}
