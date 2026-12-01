import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

class ServantAccountState extends Equatable {
  final bool isLoading;
  final bool isLoadingMoreInbox;
  final List<FollowerView> followers;
  final InboxPage? inbox;
  final List<NotificationPref> prefs;
  final List<ItemReminder> itemReminders;
  final ClaimCodeResult? claimCode;
  final String? errorMessage;

  bool get hasMoreInbox => inbox?.nextCursor?.isNotEmpty ?? false;

  @override
  List<Object?> get props => [
    isLoading,
    isLoadingMoreInbox,
    followers,
    inbox,
    prefs,
    itemReminders,
    claimCode,
    errorMessage,
  ];

  const ServantAccountState({
    this.isLoading = false,
    this.isLoadingMoreInbox = false,
    this.followers = const [],
    this.prefs = const [],
    this.itemReminders = const [],
    this.inbox,
    this.claimCode,
    this.errorMessage,
  });

  ServantAccountState copyWith({
    bool? isLoading,
    bool? isLoadingMoreInbox,
    List<FollowerView>? followers,
    InboxPage? Function()? inbox,
    List<NotificationPref>? prefs,
    List<ItemReminder>? itemReminders,
    ClaimCodeResult? Function()? claimCode,
    String? Function()? errorMessage,
  }) => ServantAccountState(
    isLoading: isLoading ?? this.isLoading,
    isLoadingMoreInbox: isLoadingMoreInbox ?? this.isLoadingMoreInbox,
    followers: followers ?? this.followers,
    inbox: inbox != null ? inbox() : this.inbox,
    prefs: prefs ?? this.prefs,
    itemReminders: itemReminders ?? this.itemReminders,
    claimCode: claimCode != null ? claimCode() : this.claimCode,
    errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
  );
}
