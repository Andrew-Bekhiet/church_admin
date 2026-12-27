import 'dart:async';

import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/core/repos/feature_flags_repository.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/utils/current_route.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_bloc.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/pending_actions_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/person_answers_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/person_answers_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_member_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_member_outcome.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_member_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_questions_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_user_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/level_and_part.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal_collection.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/program_tree_stage_def.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/resolved_person_info.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/encouragement_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/member_day_answers_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_member_without_page_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/core_api_exception_user_message.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/opens_one_page_at_a_time.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/program_levels_def_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/rule_view_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/servant_member_outcome_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_level_dialog.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_member_content.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/rule_questions_access.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// A cohort member's page, the «كراسة». [cohort] is the one the servant follows
/// him through: encouragement goes through it.
class ServantMemberScreen extends ConsumerStatefulWidget {
  final CoreCohort cohort;
  final ResolvedPersonInfo person;

  const ServantMemberScreen({
    required this.cohort,
    required this.person,
    super.key,
  });

  @override
  ConsumerState<ServantMemberScreen> createState() =>
      _ServantMemberScreenState();
}

class _ServantMemberScreenState extends ConsumerState<ServantMemberScreen>
    with OpensOnePageAtATime {
  late final ServantMemberCubit _cubit = _memberCubitForUserOf(
    ref.read(authBlocProvider),
  );

  late final PersonAnswersCubit _answers = _answersAskedWhileOnWith(
    questionsApi: ref.read(coreQuestionsApiProvider),
    featureFlags: ref.read(featureFlagsRepoProvider),
    bootstrap: ref.read(spiritualNotebookBootstrapCubitProvider),
  );
  final _openingDay = PendingActionsCubit();
  bool _isSheetOpen = false;

  @override
  void initState() {
    super.initState();
    unawaited(_cubit.loadPerson(widget.person.personRef));
  }

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);

    final launcherService = ref.read(launcherServiceProvider);

    final answersCubit = _answers;
    final colorScheme = ColorScheme.of(context);
    final textTheme = TextTheme.of(context);
    final switchDuration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : Durations.medium2;
    final bootstrap = ref.read(spiritualNotebookBootstrapCubitProvider).state;
    final treeStages =
        bootstrap.program?.treeStages ?? const <ProgramTreeStageDef>[];
    // They say whether the class or service a rule comes from is which.
    final knownCohorts = [widget.cohort, ...bootstrap.cohorts];

    return BlocProvider.value(
      value: _cubit,
      child: Scaffold(
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.person.displayName),
              Text(
                widget.cohort.name,
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        body: BlocConsumer<ServantMemberCubit, ServantMemberState>(
          // His rule read again keeps the outcome, already said by then.
          listenWhen: (previous, current) =>
              previous.runtimeType != current.runtimeType ||
              current.outcome != null && previous.outcome != current.outcome,
          listener: _reportOutcome,
          builder: (_, state) => AnimatedSwitcher(
            duration: switchDuration,
            switchInCurve: Easing.standard,
            switchOutCurve: Easing.standard,
            child: switch (state) {
              final ServantMemberWithoutPage page =>
                ServantMemberWithoutPageView(
                  key: ValueKey(page.runtimeType),
                  state: page,
                  onRetry: () =>
                      unawaited(_cubit.loadPerson(widget.person.personRef)),
                  onOpenRule: _cubit.offersRule
                      ? () => unawaited(_openRule())
                      : null,
                  levels: bootstrap.program?.levels,
                  onEditLevel: switch (page) {
                    ServantMemberUnlinked(
                      canSetLevel: true,
                      :final levelAndPart,
                    ) =>
                      () => unawaited(_editLevel(levelAndPart)),
                    _ => null,
                  },
                ),
              final ServantMemberLoaded loaded =>
                BlocConsumer<PersonAnswersCubit, PersonAnswersState>(
                  bloc: answersCubit,
                  listener: _sayAnswersNotReloaded,
                  builder: (_, answers) =>
                      BlocBuilder<PendingActionsCubit, Set<Object>>(
                        bloc: _openingDay,
                        builder: (context, opening) => ServantMemberContent(
                          openingDay: opening.whereType<String>().firstOrNull,
                          key: ServantMemberScreenKeys.content,
                          person: widget.person,
                          summary: loaded.summary,
                          treeStages: treeStages,
                          lastSevenDays: loaded.lastSevenDays,
                          medals: loaded.medals,
                          isSendingEncouragement:
                              loaded.writeOnItsWay ==
                              ServantMemberWrite.encouragement,
                          encouragementSent: loaded.encouragementSent,
                          ruleSummary: loaded.rule?.summaryIn(
                            texts,
                            known: knownCohorts,
                          ),
                          answers: answers,
                          onRetryAnswers: () => unawaited(_answers.load()),
                          onOpenAnswers: () => unawaited(_openAnswers()),
                          onRefresh: () => (
                            _cubit.loadPerson(widget.person.personRef),
                            _answers.reload(),
                          ).wait,
                          onSendEncouragement: widget.cohort.isServantsCohort
                              ? null
                              : () => unawaited(_sendEncouragement(context)),
                          onOpenMedals: () =>
                              unawaited(_openMedals(loaded.medals)),
                          onOpenRule: () => unawaited(_openRule()),
                          levelName: bootstrap.program?.levels.levelNameIn(
                            texts,
                            loaded.summary.levelAndPart.level,
                          ),
                          isSavingLevel:
                              loaded.writeOnItsWay == ServantMemberWrite.level,
                          onEditLevel: loaded.canSetLevel
                              ? () => unawaited(
                                  _editLevel(loaded.summary.levelAndPart),
                                )
                              : null,
                          onDaySelected: (day) =>
                              unawaited(_openDayDetails(day, knownCohorts)),
                          onCall: (phone) =>
                              unawaited(launcherService.launchCall(phone)),
                        ),
                      ),
                ),
            },
          ),
        ),
      ),
    );
  }

  void _sayAnswersNotReloaded(BuildContext context, PersonAnswersState state) {
    // The list over this page says its own.
    if (state case PersonAnswersReloadFailed(:final error)
        when context.isCurrentRoute) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error.userMessage,
            key: ServantMemberScreenKeys.answersReloadError,
          ),
        ),
      );
    }
  }

  // Says what became of an encouragement or a level, and reloads the cohorts
  // when the Core no longer lets him follow this person.
  void _reportOutcome(BuildContext context, ServantMemberState state) {
    // His answers are asked for only where they can show.
    if (state is ServantMemberLoaded &&
        _answers.state is PersonAnswersLoading) {
      unawaited(_answers.load());
    }
    // A write answered after its page was replaced is said too.
    final outcome = state.outcome;
    final isRefused = switch (outcome) {
      null => switch (state) {
        ServantMemberLoadFailed(error: CoreForbiddenException()) => true,
        _ => false,
      },
      EncouragementFailed(error: CoreForbiddenException()) ||
      LevelSaveFailed(error: CoreForbiddenException()) => true,
      _ => false,
    };
    if (isRefused) {
      unawaited(
        ref.read(spiritualNotebookBootstrapCubitProvider).load(force: true),
      );
    }
    final message = outcome?.messageInWords;
    if (message == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message, key: ServantMemberScreenKeys.outcome)),
    );
  }

  Future<void> _sendEncouragement(BuildContext context) async {
    final texts = Translations.of(context).notebookClass;

    if (_isSheetOpen) return;
    _isSheetOpen = true;
    final String? text;
    try {
      text = await EncouragementSheet.show(
        context,
        title: texts.encouragement.forMemberTitle(
          name: widget.person.firstName,
        ),
      );
    } finally {
      _isSheetOpen = false;
    }
    if (text == null || !context.mounted) return;

    await _cubit.sendEncouragement(
      cohortId: widget.cohort.id,
      personRef: widget.person.personRef,
      text: text,
    );
  }

  // Reads his rule again when its screen closes, as it may have changed.
  Future<void> _openRule() => openPageUnlessOneIsOpen(
    () => ServantMemberRuleRoute(
      cohort: widget.cohort,
      person: widget.person,
    ).pushForResult<void>(context),
    onClosed: (_) async {
      if (_cubit.isClosed) return;

      await _cubit.reloadRule(widget.person.personRef);
    },
  );

  Future<void> _editLevel(LevelAndPart? current) async {
    if (_isSheetOpen) return;
    _isSheetOpen = true;
    final LevelAndPart? choice;
    try {
      choice = await ServantLevelDialog.show(
        context,
        levels: ref
            .read(spiritualNotebookBootstrapCubitProvider)
            .state
            .program
            ?.levels,
        current: current,
      );
    } finally {
      _isSheetOpen = false;
    }
    if (choice == null || !mounted) return;

    await _cubit.setLevel(widget.person.personRef, choice);
  }

  Future<void> _openMedals(MedalCollection medals) => openPageUnlessOneIsOpen(
    () => ServantMemberMedalsRoute(
      title: Translations.of(
        context,
      ).notebookMedals.memberTitle(name: widget.person.firstName),
      medals: medals,
    ).pushForResult<void>(context),
  );

  Future<void> _openAnswers() => openPageUnlessOneIsOpen(
    () => PersonAnswersRoute(
      cohort: widget.cohort,
      person: widget.person,
      answers: _answers,
    ).pushForResult<void>(context),
  );

  // His marks on [day]; [knownCohorts] say whether a rule that raised a
  // target is a class's or a service's.
  Future<void> _openDayDetails(
    String day,
    List<CoreCohort> knownCohorts,
  ) async {
    final texts = Translations.of(context).notebookClass;

    if (_isSheetOpen) return;
    _isSheetOpen = true;
    try {
      DayView? dayView;
      await _openingDay.run(day, () async {
        dayView = await _cubit.tryFetchPersonDay(widget.person.personRef, day);
      });
      if (!mounted ||
          !context.isCurrentRoute ||
          _cubit.state is! ServantMemberLoaded) {
        return;
      }
      final read = dayView;
      if (read == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(texts.memberDay.loadFailed)),
        );

        return;
      }

      await MemberDayAnswersView.show(
        context,
        day: read,
        knownCohorts: knownCohorts,
        answers: _answers,
      );
    } finally {
      _isSheetOpen = false;
    }
  }

  ServantMemberCubit _memberCubitForUserOf(AuthBloc authBloc) =>
      ServantMemberCubit(
        cohort: widget.cohort,
        readRole: () => CoreUserRole.of(authBloc.currentUserData),
        supervisionApi: ref.read(coreSupervisionApiProvider),
        featureFlags: ref.read(featureFlagsRepoProvider),
      );

  // An answers page may outlive this one and still ask, so nothing here reads
  // the ref later.
  PersonAnswersCubit _answersAskedWhileOnWith({
    required CoreQuestionsApi questionsApi,
    required FeatureFlagsRepository featureFlags,
    required SpiritualNotebookBootstrapCubit bootstrap,
  }) => PersonAnswersCubit(
    personRef: widget.person.personRef,
    questionsApi: questionsApi,
    areAnswersAsked: () =>
        featureFlags.enableSpiritualNotebookSupervision &&
        bootstrap.state.hasRuleQuestionsWith(featureFlags),
  );

  @override
  void dispose() {
    unawaited(_cubit.close());
    unawaited(_answers.close());
    unawaited(_openingDay.close());

    super.dispose();
  }
}

abstract final class ServantMemberScreenKeys extends WidgetKeys {
  static const Key outcome = ValueKey((ServantMemberScreenKeys, #outcome));
  static const Key answersReloadError = ValueKey(
    (ServantMemberScreenKeys, #answersReloadError),
  );
  static const Key loading = ValueKey((ServantMemberScreenKeys, #loading));
  static const Key comingSoon = ValueKey(
    (ServantMemberScreenKeys, #comingSoon),
  );
  static const Key notSynced = ValueKey((ServantMemberScreenKeys, #notSynced));
  static const Key featureDisabled = ValueKey(
    (ServantMemberScreenKeys, #featureDisabled),
  );
  static const Key loadFailed = ValueKey(
    (ServantMemberScreenKeys, #loadFailed),
  );
  static const Key unlinked = ValueKey((ServantMemberScreenKeys, #unlinked));
  static const Key content = ValueKey((ServantMemberScreenKeys, #content));
}
