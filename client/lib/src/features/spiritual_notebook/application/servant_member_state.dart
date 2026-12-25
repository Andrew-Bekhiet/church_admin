import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

sealed class ServantMemberState extends Equatable {
  @override
  List<Object?> get props => [];

  const ServantMemberState();
}

final class ServantMemberLoading extends ServantMemberState {
  const ServantMemberLoading();
}

/// Follow-up is off (`spiritual_notebook_supervision`): «قريبا», and nothing
/// was asked of the Core.
final class ServantMemberComingSoon extends ServantMemberState {
  const ServantMemberComingSoon();
}

/// 404 `person_not_synced`: he has not reached the Core yet.
final class ServantMemberNotSynced extends ServantMemberState {
  const ServantMemberNotSynced();
}

/// 403 `feature_disabled`: his notebook is off.
final class ServantMemberFeatureDisabled extends ServantMemberState {
  const ServantMemberFeatureDisabled();
}

final class ServantMemberLoadFailed extends ServantMemberState {
  final CoreApiException error;

  @override
  List<Object?> get props => [error];

  const ServantMemberLoadFailed(this.error);
}

/// `linked: false`: he has not activated the app, so there is no progress.
final class ServantMemberUnlinked extends ServantMemberState {
  const ServantMemberUnlinked();
}

/// His progress.
class ServantMemberLoaded extends ServantMemberState {
  final PersonSummary summary;

  /// The last seven Cairo days, oldest first.
  final List<DayRangeItem> lastSevenDays;
  final MedalCollection medals;

  /// His rule, for «قانونه الروحي»; none when it could not be read.
  final RuleView? rule;

  final bool encouragementSent;

  /// The Core refused to let this servant set his level.
  final bool isLevelForbidden;

  @override
  List<Object?> get props => [
    summary,
    lastSevenDays,
    medals,
    rule,
    encouragementSent,
    isLevelForbidden,
  ];

  const ServantMemberLoaded({
    required this.summary,
    required this.lastSevenDays,
    required this.medals,
    this.encouragementSent = false,
    this.isLevelForbidden = false,
    this.rule,
  });

  ServantMemberLoaded.from(
    ServantMemberLoaded loaded, {
    bool? encouragementSent,
    bool? isLevelForbidden,
  }) : this(
         summary: loaded.summary,
         lastSevenDays: loaded.lastSevenDays,
         medals: loaded.medals,
         rule: loaded.rule,
         encouragementSent: encouragementSent ?? loaded.encouragementSent,
         isLevelForbidden: isLevelForbidden ?? loaded.isLevelForbidden,
       );

  /// His page with [rule] read again, in the same state: an encouragement
  /// shown as sent stays so.
  ServantMemberLoaded withRule(RuleView rule) => ServantMemberLoaded(
    summary: summary,
    lastSevenDays: lastSevenDays,
    medals: medals,
    rule: rule,
    encouragementSent: encouragementSent,
    isLevelForbidden: isLevelForbidden,
  );
}

/// An encouragement is on its way.
final class ServantMemberEncouraging extends ServantMemberLoaded {
  ServantMemberEncouraging.from(super.loaded)
    : super.from(encouragementSent: false);

  @override
  ServantMemberEncouraging withRule(RuleView rule) =>
      ServantMemberEncouraging.from(super.withRule(rule));
}

final class ServantMemberEncouraged extends ServantMemberLoaded {
  ServantMemberEncouraged.from(super.loaded)
    : super.from(encouragementSent: true);

  @override
  ServantMemberEncouraged withRule(RuleView rule) =>
      ServantMemberEncouraged.from(super.withRule(rule));
}

/// The Core took the encouragement but did not send it: `skipped.reason` is
/// `not_linked` or `outside_assignment`.
final class ServantMemberEncouragementSkipped extends ServantMemberLoaded {
  final String reason;

  @override
  List<Object?> get props => [...super.props, reason];

  ServantMemberEncouragementSkipped.from(super.loaded, this.reason)
    : super.from();

  @override
  ServantMemberEncouragementSkipped withRule(RuleView rule) =>
      ServantMemberEncouragementSkipped.from(super.withRule(rule), reason);
}

final class ServantMemberEncourageFailed extends ServantMemberLoaded {
  final CoreApiException error;

  @override
  List<Object?> get props => [...super.props, error];

  ServantMemberEncourageFailed.from(super.loaded, this.error) : super.from();

  @override
  ServantMemberEncourageFailed withRule(RuleView rule) =>
      ServantMemberEncourageFailed.from(super.withRule(rule), error);
}

final class ServantMemberLevelSaving extends ServantMemberLoaded {
  ServantMemberLevelSaving.from(super.loaded) : super.from();

  @override
  ServantMemberLevelSaving withRule(RuleView rule) =>
      ServantMemberLevelSaving.from(super.withRule(rule));
}

final class ServantMemberLevelSaved extends ServantMemberLoaded {
  /// The day the level counts from (`YYYY-MM-DD`).
  final String levelSince;

  @override
  List<Object?> get props => [...super.props, levelSince];

  ServantMemberLevelSaved.from(super.loaded, this.levelSince) : super.from();

  @override
  ServantMemberLevelSaved withRule(RuleView rule) =>
      ServantMemberLevelSaved.from(super.withRule(rule), levelSince);
}

final class ServantMemberLevelSaveFailed extends ServantMemberLoaded {
  final CoreApiException error;

  @override
  List<Object?> get props => [...super.props, error];

  ServantMemberLevelSaveFailed.from(super.loaded, this.error)
    : super.from(
        isLevelForbidden: error is CoreForbiddenException ? true : null,
      );

  @override
  ServantMemberLevelSaveFailed withRule(RuleView rule) =>
      ServantMemberLevelSaveFailed.from(super.withRule(rule), error);
}
