import 'dart:async';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/logging/domain/models/log_record.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/repos/feature_flags_repository.dart';
import 'package:church_admin/src/core/services/database_service.dart';
import 'package:church_admin/src/core/services/functions_service.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_event.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_state.dart';
import 'package:church_admin/src/features/auth/data/repos/auth_repository.dart';
import 'package:church_admin/src/features/auth/data/repos/auth_storage.dart';
import 'package:church_admin/src/features/auth/domain/models/auth_attempt_outcome.dart';
import 'package:church_admin/src/features/auth/domain/models/auth_exception.dart';
import 'package:church_admin/src/features/auth/domain/models/auth_user.dart';
import 'package:church_admin/src/features/auth/domain/models/sign_out_source.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:clock/clock.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rxdart/rxdart.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  static AuthBloc get I => globalProviderContainer.read(authBlocProvider);

  static bool _isSettled(AuthState state) => switch (state) {
    AuthLoading() => false,
    AuthAuthenticated(:final authUser, :final userData) =>
      authUser.hasuraUserId == null || userData != null,
    _ => true,
  };

  final AuthRepository _authRepository;
  final DatabaseService _databaseService;
  final AuthStorage _authStorage;
  final Stream<bool> _connectivityStream;
  final FunctionsService _functionsService;
  final FeatureFlagsRepository _featureFlagsRepository;
  final AnalyticsService _analyticsService;
  final LoggingService _loggingService;

  Timer? _refreshTokenTimer;

  bool get isSignedIn => state.unwrapped is AuthAuthenticated;

  bool get isApproved => state.isApproved;

  AuthUser? get currentUser => state.currentUser;

  User? get currentUserData => state.currentUserData;

  String? get currentIdToken => state.currentUser?.idToken;

  Stream<AuthUser?> get userStream =>
      stream.map((_) => currentUser).startWith(currentUser).distinct();

  Stream<User?> get userDataStream =>
      stream.map((_) => currentUserData).startWith(currentUserData).distinct();

  Stream<String?> get idTokenStream =>
      stream.map((_) => currentIdToken).startWith(currentIdToken).distinct();

  Stream<bool> get isSignedInStream =>
      stream.map((_) => isSignedIn).startWith(isSignedIn).distinct();

  Future<void> get loaded => _isSettled(state)
      ? Future.value()
      : stream
            .firstWhere(_isSettled)
            .then<void>((_) => null)
            .timeout(const Duration(seconds: 8), onTimeout: () => null);

  AuthBloc({
    required this._authRepository,
    required this._databaseService,
    required this._authStorage,
    required this._connectivityStream,
    required this._functionsService,
    required this._featureFlagsRepository,
    required this._analyticsService,
    required this._loggingService,
    bool loadCachedUser = true,
  }) : super(const AuthInitial()) {
    on<ListenToSubscriptions>(
      _onListenToSubscriptions,
      transformer: (events, mapper) => events
          .scan(
            (_, event, i) => i == 0
                ? event
                : throw Exception('Already listening to subscriptions'),
            const ListenToSubscriptions(),
          )
          .switchMap(mapper),
    );
    on<SignInWithEmailPassword>(_onSignInWithEmailPassword);
    on<SignUpWithEmailPassword>(_onSignUpWithEmailPassword);
    on<SendPasswordResetEmail>(_onSendPasswordResetEmail);
    on<SignOut>(_onSignOut);
    on<ReloadUser>(_onReloadUser);
    on<ApplyInvitationCode>(_onApplyInvitationCode);
    on<SendEmailVerification>(_onSendEmailVerification);

    add(ListenToSubscriptions(loadCachedUser: loadCachedUser));
  }

  Future<void> _onListenToSubscriptions(
    ListenToSubscriptions event,
    Emitter<AuthState> emit,
  ) async {
    await Future.wait([
      _listenToUserChanges(emit, event),
      _listenToConnectivityChanges(emit),
    ]);
  }

  Future<void> _listenToUserChanges(
    Emitter<AuthState> emit,
    ListenToSubscriptions event,
  ) {
    final liveUserStream = _authRepository.userChanges.switchMap(
      (authUser) {
        if (authUser == null) {
          return Stream.value((null, null));
        }

        final hasuraUserId = authUser.hasuraUserId;
        if (hasuraUserId == null) {
          return Stream.value((authUser, null));
        }

        final userDataStream = _databaseService.users
            .streamSingleById(id: hasuraUserId, fullData: true)
            .map((userData) => (authUser, userData));

        if (state.unwrapped case AuthAuthenticated(userData: User())) {
          return userDataStream;
        }

        return userDataStream.startWith((authUser, null));
      },
    );

    return emit.forEach(
      (event.loadCachedUser ? _loadCachedData() : Future.value((null, null)))
          .asStream()
          .concatWith([liveUserStream])
          .distinct()
          .doOnData((data) {
            final (authUser, userData) = data;

            if (authUser == null) return;

            unawaited(_authStorage.writeSessionToCache(authUser, userData));
          }),
      onData: (data) {
        final (authUser, userData) = data;

        if (authUser == null) {
          return const AuthUnauthenticated();
        }

        _scheduleTokenRefresh(authUser);

        final hasUnclaimedAccount = authUser.hasuraUserId == null;
        if (hasUnclaimedAccount && authUser.emailVerified) {
          unawaited(_maybeClaimAccount());
        }

        return AuthAuthenticated(authUser: authUser, userData: userData);
      },
      onError: (error, stackTrace) =>
          _reportAndBuildFailureState(event, error, stackTrace, state),
    );
  }

  void _scheduleTokenRefresh(AuthUser authUser) {
    _refreshTokenTimer?.cancel();
    _refreshTokenTimer = Timer(
      authUser.tokenExpiry.difference(clock.now()),
      _refreshTokenOrSignOut,
    );
  }

  Future<void> _listenToConnectivityChanges(Emitter<AuthState> emit) {
    return emit.onEach(
      _connectivityStream.distinct().where(
        (isConnected) =>
            isConnected &&
            switch (state) {
              AuthAuthenticated(:final authUser) =>
                authUser.tokenExpiry.isBefore(
                  clock.now(),
                ),
              _ => false,
            },
      ),
      onData: (_) => unawaited(_refreshTokenOrSignOut()),
    );
  }

  Future<void> _refreshTokenOrSignOut() async {
    try {
      await _authRepository.refreshToken();
    } catch (e, stackTrace) {
      switch (e) {
        case SessionRevokedException():
          add(const SignOut(SignOutSource.sessionRevoked));

        case AuthNetworkException() || StateError():
          return;

        default:
          await LoggingService.I.exception(
            LogRecord(error: e, stackTrace: stackTrace),
          );
      }
    }
  }

  Future<(AuthUser?, User?)> _loadCachedData() async {
    final authUser = await _authStorage.getAuthDataFromCache();

    if (authUser == null) {
      return (null, null);
    }
    final userData = await _authStorage.getUserFromCache();

    return (authUser, userData);
  }

  Future<void> _onSignInWithEmailPassword(
    SignInWithEmailPassword event,
    Emitter<AuthState> emit,
  ) async {
    try {
      emit(AuthLoading(previousState: state));

      try {
        await _authRepository.signInWithEmailPassword(
          email: event.email,
          password: event.password,
        );
      } catch (e) {
        _analyticsService.track(
          SignInSubmit(AuthAnalyticsEvent.failedOutcomeOf(e)),
        );
        rethrow;
      }
      _analyticsService.track(const SignInSubmit(AuthAttemptSucceeded()));

      await _authStorage.saveUserPasswordHash(event.email, event.password);
    } catch (e, stackTrace) {
      emit(_reportAndBuildFailureState(event, e, stackTrace, state));
    }
  }

  Future<void> _onSignUpWithEmailPassword(
    SignUpWithEmailPassword event,
    Emitter<AuthState> emit,
  ) async {
    try {
      emit(AuthLoading(previousState: state));

      try {
        await _authRepository.signUpWithEmailPassword(
          email: event.email,
          password: event.password,
        );
      } catch (e) {
        _analyticsService.track(
          SignUpSubmit(AuthAnalyticsEvent.failedOutcomeOf(e)),
        );
        rethrow;
      }
      _analyticsService.track(const SignUpSubmit(AuthAttemptSucceeded()));

      await _authStorage.saveUserPasswordHash(event.email, event.password);
      await _authRepository.sendEmailVerification();
    } catch (e, stackTrace) {
      emit(_reportAndBuildFailureState(event, e, stackTrace, state));
    }
  }

  Future<void> _onSendPasswordResetEmail(
    SendPasswordResetEmail event,
    Emitter<AuthState> emit,
  ) async {
    try {
      final previousState = state;

      emit(AuthLoading(previousState: previousState));

      await _authRepository.sendPasswordResetEmail(email: event.email);
      _analyticsService.track(const PasswordResetSend(AuthAttemptSucceeded()));

      emit(previousState);
    } catch (e, stackTrace) {
      _analyticsService.track(
        PasswordResetSend(AuthAnalyticsEvent.failedOutcomeOf(e)),
      );
      emit(_reportAndBuildFailureState(event, e, stackTrace, state));
    }
  }

  Future<void> _onSignOut(
    SignOut event,
    Emitter<AuthState> emit,
  ) async {
    try {
      emit(AuthLoading(previousState: state));

      _analyticsService.track(SignOutRequest(event.source));
      await _authRepository.signOut();

      emit(const AuthUnauthenticated());
    } catch (e, stackTrace) {
      emit(_reportAndBuildFailureState(event, e, stackTrace, state));
    }
  }

  Future<void> _onReloadUser(
    ReloadUser event,
    Emitter<AuthState> emit,
  ) async {
    try {
      final previousState = state;
      emit(AuthLoading(previousState: previousState));
      await _authRepository.reload();

      final isVerified = currentUser?.emailVerified ?? false;
      _analyticsService.track(EmailVerificationCheck(isVerified: isVerified));
      if (!isVerified) emit(previousState);
    } catch (e, stackTrace) {
      emit(_reportAndBuildFailureState(event, e, stackTrace, state));
    }
  }

  Future<void> _maybeClaimAccount() async {
    if (!_featureFlagsRepository.enableAccountClaimingByEmail) {
      return;
    }

    final isClaimed = await _functionsService.tryClaimAccount();
    _analyticsService.track(AccountClaimByEmail(isClaimed: isClaimed));
    if (!isClaimed) return;

    await _authRepository.refreshToken();
  }

  Future<void> _onApplyInvitationCode(
    ApplyInvitationCode event,
    Emitter<AuthState> emit,
  ) async {
    try {
      emit(AuthLoading(previousState: state));

      await _functionsService.applyInvitationCode(event.code);
      await _authRepository.reload();
      await _authRepository.refreshToken();
      _analyticsService.track(
        const InvitationCodeApply(AuthAttemptSucceeded()),
      );
    } catch (e, stackTrace) {
      _analyticsService.track(
        InvitationCodeApply(AuthAnalyticsEvent.failedOutcomeOf(e)),
      );
      emit(_reportAndBuildFailureState(event, e, stackTrace, state.unwrapped));
    }
  }

  Future<void> _onSendEmailVerification(
    SendEmailVerification event,
    Emitter<AuthState> emit,
  ) async {
    try {
      final previousState = state;
      emit(AuthLoading(previousState: previousState));

      await _authRepository.sendEmailVerification();
      _analyticsService.track(const EmailVerificationResend());

      emit(previousState);
    } catch (e, stackTrace) {
      emit(_reportAndBuildFailureState(event, e, stackTrace, state));
    }
  }

  AuthExceptionState _reportAndBuildFailureState(
    AuthEvent event,
    Object error,
    StackTrace stackTrace,
    AuthState previousState,
  ) {
    unawaited(
      _loggingService.exception(
        LogRecord(
          moduleName: '$AuthBloc',
          eventName: '${event.runtimeType}',
          error: error,
          stackTrace: stackTrace,
        ),
      ),
    );

    return AuthExceptionState(
      exception: error,
      stackTrace: stackTrace,
      previousState: previousState,
    );
  }

  @override
  Future<void> close() async {
    _refreshTokenTimer?.cancel();

    return super.close();
  }
}
