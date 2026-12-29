import 'package:church_admin/src/features/spiritual_notebook/application/servant_notice.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/claim_code_result.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/follower_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/inbox_page.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/item_reminder.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/notification_pref.dart';
import 'package:equatable/equatable.dart';

sealed class ServantAccountState extends Equatable {
  @override
  List<Object?> get props => const [];

  const ServantAccountState();
}

final class ServantAccountLoading extends ServantAccountState {
  const ServantAccountLoading();
}

final class ServantAccountLoadFailed extends ServantAccountState {
  final CoreApiException error;

  @override
  List<Object?> get props => [error];

  const ServantAccountLoadFailed(this.error);
}

/// Who follows the servant, his inbox, which notifications he gets, and his
/// claim code once he asked for one.
class ServantAccountLoaded extends ServantAccountState {
  final List<FollowerView> followers;
  final InboxPage inbox;
  final List<NotificationPref> prefs;
  final List<ItemReminder> itemReminders;
  final ClaimCodeResult? claimCode;

  /// The next inbox page is on its way; independent of [isGeneratingClaimCode].
  final bool isLoadingMoreInbox;

  /// A claim code is on its way.
  final bool isGeneratingClaimCode;

  bool get hasMoreInbox => inbox.nextCursor?.isNotEmpty ?? false;

  @override
  List<Object?> get props => [
    followers,
    inbox,
    prefs,
    itemReminders,
    claimCode,
    isLoadingMoreInbox,
    isGeneratingClaimCode,
  ];

  const ServantAccountLoaded({
    required this.followers,
    required this.inbox,
    required this.prefs,
    required this.itemReminders,
    this.isLoadingMoreInbox = false,
    this.isGeneratingClaimCode = false,
    this.claimCode,
  });

  ServantAccountLoaded.from(ServantAccountLoaded loaded)
    : this(
        followers: loaded.followers,
        inbox: loaded.inbox,
        prefs: loaded.prefs,
        itemReminders: loaded.itemReminders,
        claimCode: loaded.claimCode,
        isLoadingMoreInbox: loaded.isLoadingMoreInbox,
        isGeneratingClaimCode: loaded.isGeneratingClaimCode,
      );

  ServantAccountLoaded copyWith({
    List<FollowerView>? followers,
    InboxPage? inbox,
    List<NotificationPref>? prefs,
    List<ItemReminder>? itemReminders,
    ClaimCodeResult? claimCode,
    bool? isLoadingMoreInbox,
    bool? isGeneratingClaimCode,
  }) => ServantAccountLoaded(
    followers: followers ?? this.followers,
    inbox: inbox ?? this.inbox,
    prefs: prefs ?? this.prefs,
    itemReminders: itemReminders ?? this.itemReminders,
    claimCode: claimCode ?? this.claimCode,
    isLoadingMoreInbox: isLoadingMoreInbox ?? this.isLoadingMoreInbox,
    isGeneratingClaimCode: isGeneratingClaimCode ?? this.isGeneratingClaimCode,
  );
}

/// Something to tell the servant once, over his account.
final class ServantAccountNotified extends ServantAccountLoaded {
  final ServantNotice notice;

  @override
  List<Object?> get props => [...super.props, notice];

  ServantAccountNotified.from(super.loaded, this.notice) : super.from();
}
