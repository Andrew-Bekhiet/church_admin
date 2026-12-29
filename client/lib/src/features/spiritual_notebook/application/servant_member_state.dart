import 'package:church_admin/src/features/spiritual_notebook/application/servant_member_outcome.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_range_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/level_and_part.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal_collection.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/person_summary.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_view.dart';
import 'package:equatable/equatable.dart';

sealed class ServantMemberState extends Equatable {
  /// Said once.
  final ServantMemberOutcome? outcome;

  /// The next write waits for it.
  ServantMemberWrite? get writeOnItsWay => null;

  @override
  List<Object?> get props => [outcome];

  const ServantMemberState({this.outcome});

  /// This state saying [outcome], as when a write is answered after its page
  /// was replaced.
  ServantMemberState withOutcome(ServantMemberOutcome? outcome) =>
      switch (this) {
        ServantMemberLoading() => ServantMemberLoading(outcome: outcome),
        ServantMemberComingSoon() => ServantMemberComingSoon(outcome: outcome),
        ServantMemberNotSynced() => ServantMemberNotSynced(outcome: outcome),
        ServantMemberFeatureDisabled() => ServantMemberFeatureDisabled(
          outcome: outcome,
        ),
        ServantMemberLoadFailed(:final error) => ServantMemberLoadFailed(
          error,
          outcome: outcome,
        ),
        final ServantMemberUnlinked page => ServantMemberUnlinked.from(
          page,
          writeOnItsWay: page.writeOnItsWay,
          outcome: outcome,
        ),
        final ServantMemberLoaded page => ServantMemberLoaded.from(
          page,
          writeOnItsWay: page.writeOnItsWay,
          outcome: outcome,
        ),
      };
}

/// A state with no progress of his to show.
sealed class ServantMemberWithoutPage extends ServantMemberState {
  const ServantMemberWithoutPage({super.outcome});
}

final class ServantMemberLoading extends ServantMemberWithoutPage {
  const ServantMemberLoading({super.outcome});
}

/// Follow-up is off (`spiritual_notebook_supervision`): «قريبا», and nothing
/// was asked of the Core.
final class ServantMemberComingSoon extends ServantMemberWithoutPage {
  const ServantMemberComingSoon({super.outcome});
}

/// 404 `person_not_synced`: he has not reached the Core yet.
final class ServantMemberNotSynced extends ServantMemberWithoutPage {
  const ServantMemberNotSynced({super.outcome});
}

/// 403 `feature_disabled`: his notebook is off.
final class ServantMemberFeatureDisabled extends ServantMemberWithoutPage {
  const ServantMemberFeatureDisabled({super.outcome});
}

final class ServantMemberLoadFailed extends ServantMemberWithoutPage {
  final CoreApiException error;

  @override
  List<Object?> get props => [...super.props, error];

  const ServantMemberLoadFailed(this.error, {super.outcome});
}

/// `linked: false`: he has not activated the app, so there is no progress.
/// His level can still be set.
final class ServantMemberUnlinked extends ServantMemberWithoutPage {
  /// The one saved on this page; reading him gives none.
  final LevelAndPart? levelAndPart;

  /// The servant has `set_rule` and the Core has not refused him the level.
  final bool canSetLevel;

  @override
  final ServantMemberWrite? writeOnItsWay;

  @override
  List<Object?> get props => [
    ...super.props,
    levelAndPart,
    canSetLevel,
    writeOnItsWay,
  ];

  const ServantMemberUnlinked({
    this.canSetLevel = false,
    this.levelAndPart,
    this.writeOnItsWay,
    super.outcome,
  });

  ServantMemberUnlinked.from(
    ServantMemberUnlinked page, {
    LevelAndPart? levelAndPart,
    bool? canSetLevel,
    ServantMemberWrite? writeOnItsWay,
    ServantMemberOutcome? outcome,
  }) : this(
         levelAndPart: levelAndPart ?? page.levelAndPart,
         canSetLevel: canSetLevel ?? page.canSetLevel,
         writeOnItsWay: writeOnItsWay,
         outcome: outcome,
       );
}

/// His progress.
final class ServantMemberLoaded extends ServantMemberState {
  final PersonSummary summary;

  /// The last seven Cairo days, oldest first.
  final List<DayRangeItem> lastSevenDays;
  final MedalCollection medals;

  /// His rule, for «قانونه الروحي»; none when it could not be read.
  final RuleView? rule;

  final bool encouragementSent;

  /// The servant has `set_rule` and the Core has not refused him the level.
  final bool canSetLevel;

  @override
  final ServantMemberWrite? writeOnItsWay;

  @override
  List<Object?> get props => [
    ...super.props,
    summary,
    lastSevenDays,
    medals,
    rule,
    encouragementSent,
    canSetLevel,
    writeOnItsWay,
  ];

  const ServantMemberLoaded({
    required this.summary,
    required this.lastSevenDays,
    required this.medals,
    this.encouragementSent = false,
    this.canSetLevel = false,
    this.rule,
    this.writeOnItsWay,
    super.outcome,
  });

  /// [loaded] with no write on its way and nothing to say, unless given.
  ServantMemberLoaded.from(
    ServantMemberLoaded loaded, {
    PersonSummary? summary,
    RuleView? rule,
    bool? encouragementSent,
    bool? canSetLevel,
    ServantMemberWrite? writeOnItsWay,
    ServantMemberOutcome? outcome,
  }) : this(
         summary: summary ?? loaded.summary,
         lastSevenDays: loaded.lastSevenDays,
         medals: loaded.medals,
         rule: rule ?? loaded.rule,
         encouragementSent: encouragementSent ?? loaded.encouragementSent,
         canSetLevel: canSetLevel ?? loaded.canSetLevel,
         writeOnItsWay: writeOnItsWay,
         outcome: outcome,
       );

  /// His page with [rule] read again, in the same state.
  ServantMemberLoaded withRule(RuleView rule) => ServantMemberLoaded.from(
    this,
    rule: rule,
    writeOnItsWay: writeOnItsWay,
    outcome: outcome,
  );

  /// [read], keeping a level the Core has refused him, a sent encouragement,
  /// a write on its way and a rule that [read] could not get.
  ServantMemberLoaded mergedWith(ServantMemberLoaded read) =>
      ServantMemberLoaded.from(
        read,
        rule: read.rule ?? rule,
        encouragementSent: encouragementSent,
        canSetLevel: canSetLevel && read.canSetLevel,
        writeOnItsWay: writeOnItsWay,
      );

  /// A write on its way stays: its own answer speaks.
  ServantMemberLoaded withRefreshError(CoreApiException error) =>
      writeOnItsWay != null
      ? this
      : ServantMemberLoaded.from(this, outcome: RefreshFailed(error));
}

enum ServantMemberWrite { encouragement, level }
