import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_session_tokens.dart';
import 'package:equatable/equatable.dart';

sealed class CoreSessionState extends Equatable {
  @override
  List<Object?> get props => const [];

  const CoreSessionState();
}

final class CoreSessionInitial extends CoreSessionState {
  const CoreSessionInitial();
}

final class CoreSessionLoading extends CoreSessionState {
  const CoreSessionLoading();
}

final class CoreSessionReady extends CoreSessionState {
  final CoreSessionTokens tokens;

  @override
  List<Object?> get props => [tokens];

  const CoreSessionReady({required this.tokens});
}

final class CoreSessionNotProvisioned extends CoreSessionState {
  const CoreSessionNotProvisioned();
}

final class CoreSessionUnavailable extends CoreSessionState {
  final CoreApiException error;

  @override
  List<Object?> get props => [error];

  const CoreSessionUnavailable({required this.error});
}

final class CoreSessionSignedOut extends CoreSessionState {
  const CoreSessionSignedOut();
}
