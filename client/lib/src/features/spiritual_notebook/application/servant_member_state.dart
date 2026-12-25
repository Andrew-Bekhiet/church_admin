import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

sealed class ServantMemberState extends Equatable {
  /// What is to be said once, beyond the kind of the state.
  Object? get news => null;

  const ServantMemberState();
}

/// A state with no progress of his to show.
sealed class ServantMemberAway extends ServantMemberState {
  /// A write answered after its page was replaced.
  final ServantMemberLoaded? answered;

  @override
  Object? get news => answered;

  @override
  List<Object?> get props => [answered];

  const ServantMemberAway({this.answered});

  ServantMemberAway withAnswered(ServantMemberLoaded answered);
}

final class ServantMemberLoading extends ServantMemberAway {
  const ServantMemberLoading({super.answered});

  @override
  ServantMemberLoading withAnswered(ServantMemberLoaded answered) =>
      ServantMemberLoading(answered: answered);
}

/// Follow-up is off (`spiritual_notebook_supervision`): «قريبا», and nothing
/// was asked of the Core.
final class ServantMemberComingSoon extends ServantMemberAway {
  const ServantMemberComingSoon({super.answered});

  @override
  ServantMemberComingSoon withAnswered(ServantMemberLoaded answered) =>
      ServantMemberComingSoon(answered: answered);
}

/// 404 `person_not_synced`: he has not reached the Core yet.
final class ServantMemberNotSynced extends ServantMemberAway {
  const ServantMemberNotSynced({super.answered});

  @override
  ServantMemberNotSynced withAnswered(ServantMemberLoaded answered) =>
      ServantMemberNotSynced(answered: answered);
}

/// 403 `feature_disabled`: his notebook is off.
final class ServantMemberFeatureDisabled extends ServantMemberAway {
  const ServantMemberFeatureDisabled({super.answered});

  @override
  ServantMemberFeatureDisabled withAnswered(ServantMemberLoaded answered) =>
      ServantMemberFeatureDisabled(answered: answered);
}

final class ServantMemberLoadFailed extends ServantMemberAway {
  final CoreApiException error;

  @override
  List<Object?> get props => [...super.props, error];

  const ServantMemberLoadFailed(this.error, {super.answered});

  @override
  ServantMemberLoadFailed withAnswered(ServantMemberLoaded answered) =>
      ServantMemberLoadFailed(error, answered: answered);
}

/// `linked: false`: he has not activated the app, so there is no progress.
final class ServantMemberUnlinked extends ServantMemberAway {
  const ServantMemberUnlinked({super.answered});

  @override
  ServantMemberUnlinked withAnswered(ServantMemberLoaded answered) =>
      ServantMemberUnlinked(answered: answered);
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

  /// The servant has `set_rule` and the Core has not refused him the level.
  final bool canSetLevel;

  /// Why the page shown could not be read again.
  final CoreApiException? refreshError;

  @override
  Object? get news => refreshError;

  @override
  List<Object?> get props => [
    summary,
    lastSevenDays,
    medals,
    rule,
    encouragementSent,
    canSetLevel,
    refreshError,
  ];

  const ServantMemberLoaded({
    required this.summary,
    required this.lastSevenDays,
    required this.medals,
    this.encouragementSent = false,
    this.canSetLevel = false,
    this.rule,
    this.refreshError,
  });

  ServantMemberLoaded.from(
    ServantMemberLoaded loaded, {
    PersonSummary? summary,
    RuleView? rule,
    bool? encouragementSent,
    bool? canSetLevel,
    CoreApiException? refreshError,
  }) : this(
         summary: summary ?? loaded.summary,
         lastSevenDays: loaded.lastSevenDays,
         medals: loaded.medals,
         rule: rule ?? loaded.rule,
         encouragementSent: encouragementSent ?? loaded.encouragementSent,
         canSetLevel: canSetLevel ?? loaded.canSetLevel,
         refreshError: refreshError,
       );

  /// His page with [rule] read again, in the same state.
  ServantMemberLoaded withRule(RuleView rule) =>
      ServantMemberLoaded.from(this, rule: rule);

  /// The page as [read] has it now. [isAnswered] says a write was answered
  /// while it was read, which the read may predate.
  ServantMemberLoaded readAgain(
    ServantMemberLoaded read, {
    required bool isAnswered,
  }) => _taking(read);

  ServantMemberLoaded withRefreshError(CoreApiException error) =>
      ServantMemberLoaded.from(this, refreshError: error);

  /// [read], keeping a level the Core has refused him.
  ServantMemberLoaded _taking(ServantMemberLoaded read) =>
      ServantMemberLoaded.from(
        read,
        canSetLevel: canSetLevel && read.canSetLevel,
      );
}

/// A write is on its way: the next one waits for it.
sealed class ServantMemberWriting extends ServantMemberLoaded {
  ServantMemberWriting.from(super.loaded, {super.encouragementSent})
    : super.from();

  @override
  ServantMemberWriting withRule(RuleView rule);

  @override
  ServantMemberWriting readAgain(
    ServantMemberLoaded read, {
    required bool isAnswered,
  });

  /// Still on its way: its own answer speaks.
  @override
  ServantMemberWriting withRefreshError(CoreApiException error) => this;
}

/// An encouragement is on its way.
final class ServantMemberEncouraging extends ServantMemberWriting {
  ServantMemberEncouraging.from(super.loaded)
    : super.from(encouragementSent: false);

  @override
  ServantMemberEncouraging withRule(RuleView rule) =>
      ServantMemberEncouraging.from(
        ServantMemberLoaded.from(this, rule: rule),
      );

  @override
  ServantMemberEncouraging readAgain(
    ServantMemberLoaded read, {
    required bool isAnswered,
  }) => ServantMemberEncouraging.from(_taking(read));
}

final class ServantMemberLevelSaving extends ServantMemberWriting {
  ServantMemberLevelSaving.from(super.loaded) : super.from();

  @override
  ServantMemberLevelSaving withRule(RuleView rule) =>
      ServantMemberLevelSaving.from(
        ServantMemberLoaded.from(this, rule: rule),
      );

  @override
  ServantMemberLevelSaving readAgain(
    ServantMemberLoaded read, {
    required bool isAnswered,
  }) => ServantMemberLevelSaving.from(_taking(read));
}

final class ServantMemberEncouraged extends ServantMemberLoaded {
  ServantMemberEncouraged.from(super.loaded)
    : super.from(encouragementSent: true);

  @override
  ServantMemberEncouraged withRule(RuleView rule) =>
      ServantMemberEncouraged.from(super.withRule(rule));

  @override
  ServantMemberLoaded readAgain(
    ServantMemberLoaded read, {
    required bool isAnswered,
  }) =>
      isAnswered ? ServantMemberEncouraged.from(_taking(read)) : _taking(read);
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

  @override
  ServantMemberLoaded readAgain(
    ServantMemberLoaded read, {
    required bool isAnswered,
  }) => isAnswered
      ? ServantMemberEncouragementSkipped.from(_taking(read), reason)
      : _taking(read);
}

final class ServantMemberEncourageFailed extends ServantMemberLoaded {
  final CoreApiException error;

  @override
  List<Object?> get props => [...super.props, error];

  ServantMemberEncourageFailed.from(super.loaded, this.error) : super.from();

  @override
  ServantMemberEncourageFailed withRule(RuleView rule) =>
      ServantMemberEncourageFailed.from(super.withRule(rule), error);

  @override
  ServantMemberLoaded readAgain(
    ServantMemberLoaded read, {
    required bool isAnswered,
  }) => isAnswered
      ? ServantMemberEncourageFailed.from(_taking(read), error)
      : _taking(read);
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

  @override
  ServantMemberLoaded readAgain(
    ServantMemberLoaded read, {
    required bool isAnswered,
  }) => isAnswered
      ? ServantMemberLevelSaved.from(
          ServantMemberLoaded.from(
            _taking(read),
            summary: read.summary.copyWith(
              level: summary.level,
              part: summary.part,
            ),
            encouragementSent: encouragementSent,
          ),
          levelSince,
        )
      : _taking(read);
}

final class ServantMemberLevelSaveFailed extends ServantMemberLoaded {
  final CoreApiException error;

  @override
  List<Object?> get props => [...super.props, error];

  ServantMemberLevelSaveFailed.from(super.loaded, this.error)
    : super.from(
        canSetLevel: error is CoreForbiddenException ? false : null,
      );

  @override
  ServantMemberLevelSaveFailed withRule(RuleView rule) =>
      ServantMemberLevelSaveFailed.from(super.withRule(rule), error);

  @override
  ServantMemberLoaded readAgain(
    ServantMemberLoaded read, {
    required bool isAnswered,
  }) => isAnswered
      ? ServantMemberLevelSaveFailed.from(_taking(read), error)
      : _taking(read);
}
