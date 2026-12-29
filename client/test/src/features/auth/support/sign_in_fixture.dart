import 'dart:async';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_bloc.dart';
import 'package:church_admin/src/features/auth/data/repos/auth_storage.dart';
import 'package:church_admin/src/features/auth/domain/models/auth_user.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../fakes/fake_feature_flags_repo.dart';
import '../../../fakes/fake_logging_service.dart';
import '../../../fakes/in_memory_auth_repository.dart';
import '../../../fakes/mock_database_service.dart';
import '../../../fakes/mock_functions_service.dart';
import '../../../material_ui_test_app.dart';

class _MockAuthStorage extends Mock implements AuthStorage {}

/// The real sign-in bloc over accounts kept in memory.
class SignInFixture {
  static void registerFallbackValues() => registerFallbackValue(
    const AuthUser(uid: '', email: '', emailVerified: false, idToken: ''),
  );

  final InMemoryAuthRepository accounts;
  final AuthBloc bloc;

  SignInFixture(this.accounts) : bloc = _createBloc(accounts);

  Future<void> pumpScreen(WidgetTester tester, Widget screen) async {
    initGlobalProviderContainer([
      authBlocProvider.overrideWithValue(bloc),
      analyticsServiceProvider.overrideWithValue(
        AnalyticsService([], FakeLoggingService()),
      ),
      loggingServiceProvider.overrideWithValue(FakeLoggingService()),
    ]);
    await tester.pumpWidget(
      MaterialUiTestApp.withThemeAndLocale(child: screen),
    );
    await tester.pumpAndSettle();
  }

  /// Ends the token refresh timer, which must not outlive a widget test. Not
  /// awaited: the closing futures never complete under a widget test's clock.
  void close() {
    unawaited(bloc.close());
    unawaited(accounts.dispose());
  }

  static AuthBloc _createBloc(InMemoryAuthRepository accounts) {
    final storage = _MockAuthStorage();
    when(
      () => storage.writeSessionToCache(any(), any()),
    ).thenAnswer((_) async {});
    when(
      () => storage.saveUserPasswordHash(any(), any()),
    ).thenAnswer((_) async {});

    return AuthBloc(
      authRepository: accounts,
      authStorage: storage,
      databaseService: MockDatabaseService(),
      connectivityStream: Stream.value(true),
      functionsService: MockFunctionsService(),
      featureFlagsRepository: FakeFeatureFlagsRepo(
        enableAccountClaimingByEmail: false,
      ),
      analyticsService: AnalyticsService([], FakeLoggingService()),
      loggingService: FakeLoggingService(),
      loadCachedUser: false,
    );
  }
}
