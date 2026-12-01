import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

class ServantAccountState extends Equatable {
  final bool isLoading;
  final List<FollowerView> followers;
  final InboxPage? inbox;
  final List<NotificationPref> prefs;
  final ClaimCodeResult? claimCode;
  final String? errorMessage;

  @override
  List<Object?> get props => [
    isLoading,
    followers,
    inbox,
    prefs,
    claimCode,
    errorMessage,
  ];

  const ServantAccountState({
    this.isLoading = false,
    this.followers = const [],
    this.prefs = const [],
    this.inbox,
    this.claimCode,
    this.errorMessage,
  });

  ServantAccountState copyWith({
    bool? isLoading,
    List<FollowerView>? followers,
    InboxPage? Function()? inbox,
    List<NotificationPref>? prefs,
    ClaimCodeResult? Function()? claimCode,
    String? Function()? errorMessage,
  }) => ServantAccountState(
    isLoading: isLoading ?? this.isLoading,
    followers: followers ?? this.followers,
    inbox: inbox != null ? inbox() : this.inbox,
    prefs: prefs ?? this.prefs,
    claimCode: claimCode != null ? claimCode() : this.claimCode,
    errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
  );
}
