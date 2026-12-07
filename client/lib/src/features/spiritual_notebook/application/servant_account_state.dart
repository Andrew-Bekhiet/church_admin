import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

class ServantAccountState extends Equatable {
  final bool isLoading;
  final bool isLoadingMoreInbox;
  final bool isGeneratingClaimCode;
  final List<FollowerView> followers;
  final InboxPage? inbox;
  final List<NotificationPref> prefs;
  final List<ItemReminder> itemReminders;
  final ClaimCodeResult? claimCode;

  /// The latest thing to tell the servant once.
  final ServantNotice? notice;

  bool get hasMoreInbox => inbox?.nextCursor?.isNotEmpty ?? false;

  @override
  List<Object?> get props => [
    isLoading,
    isLoadingMoreInbox,
    isGeneratingClaimCode,
    followers,
    inbox,
    prefs,
    itemReminders,
    claimCode,
    notice,
  ];

  const ServantAccountState({
    this.isLoading = false,
    this.isLoadingMoreInbox = false,
    this.isGeneratingClaimCode = false,
    this.followers = const [],
    this.prefs = const [],
    this.itemReminders = const [],
    this.inbox,
    this.claimCode,
    this.notice,
  });

  ServantAccountState copyWith({
    bool? isLoading,
    bool? isLoadingMoreInbox,
    bool? isGeneratingClaimCode,
    List<FollowerView>? followers,
    InboxPage? Function()? inbox,
    List<NotificationPref>? prefs,
    List<ItemReminder>? itemReminders,
    ClaimCodeResult? Function()? claimCode,
    ServantNotice? notice,
  }) => ServantAccountState(
    isLoading: isLoading ?? this.isLoading,
    isLoadingMoreInbox: isLoadingMoreInbox ?? this.isLoadingMoreInbox,
    isGeneratingClaimCode: isGeneratingClaimCode ?? this.isGeneratingClaimCode,
    followers: followers ?? this.followers,
    inbox: inbox != null ? inbox() : this.inbox,
    prefs: prefs ?? this.prefs,
    itemReminders: itemReminders ?? this.itemReminders,
    claimCode: claimCode != null ? claimCode() : this.claimCode,
    notice: notice ?? this.notice,
  );
}
