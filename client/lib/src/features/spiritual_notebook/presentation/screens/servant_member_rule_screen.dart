import 'dart:async';

import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/utils/current_route.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/rule_questions_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_member_rule_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_member_rule_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_user_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/resolved_person_info.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/standing_questions_changes.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_member_rule_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/bring_into_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/core_api_exception_user_message.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/leaving_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/level_saved_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/notebook_skeleton_shape.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/old_answers_notes.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/rule_save_error_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/core_status_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/notebook_skeleton.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_save_bar.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/unsaved_changes_guard.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/rule_questions_access.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// A cohort member's rule, «القانون». Only a servant with `set_rule` on
/// [cohort] sees the editor.
class ServantMemberRuleScreen extends ConsumerStatefulWidget {
  final ResolvedPersonInfo person;
  final CoreCohort cohort;

  const ServantMemberRuleScreen({
    required this.person,
    required this.cohort,
    super.key,
  });

  @override
  ConsumerState<ServantMemberRuleScreen> createState() =>
      _ServantMemberRuleScreenState();
}

class _ServantMemberRuleScreenState
    extends ConsumerState<ServantMemberRuleScreen> {
  late final ServantMemberRuleCubit _cubit = ServantMemberRuleCubit(
    personRef: widget.person.personRef,
    cohort: widget.cohort,
    supervisionApi: ref.read(coreSupervisionApiProvider),
    groupRulesApi: ref.read(coreGroupRulesApiProvider),
    role: CoreUserRole.of(ref.read(authBlocProvider).currentUserData),
    featureFlags: ref.read(featureFlagsRepoProvider),
  );

  // None while questions are off, so nothing is asked of the Core.
  RuleQuestionsCubit? _questions;

  bool _isOnStandingQuestions = false;
  final GlobalKey _problemKey = GlobalKey();

  List<CoreCohort> get _knownCohorts => [
    widget.cohort,
    ...ref.read(spiritualNotebookBootstrapCubitProvider).state.cohorts,
  ];

  @override
  void initState() {
    super.initState();
    unawaited(_cubit.loadRule());
    if (ref
        .read(spiritualNotebookBootstrapCubitProvider)
        .state
        .hasRuleQuestionsWith(ref.read(featureFlagsRepoProvider))) {
      final questions = _questions = RuleQuestionsCubit(
        questionsApi: ref.read(coreQuestionsApiProvider),
      );
      unawaited(questions.load());
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).notebookRules;
    final switchDuration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : Durations.medium2;

    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _cubit),
        if (_questions case final questions?)
          BlocProvider.value(value: questions),
      ],
      child: BlocConsumer<ServantMemberRuleCubit, ServantMemberRuleState>(
        listener: _reportOutcome,
        builder: (_, state) => UnsavedChangesGuard(
          hasUnsavedChanges:
              state is ServantMemberRuleLoaded && state.hasUnsavedChanges,
          isSaving: state is ServantMemberRuleSaving,
          words: LeavingWords.ruleEditor(
            isSaving: state is ServantMemberRuleSaving,
          ),
          child: Scaffold(
            appBar: AppBar(
              title: Text(
                texts.memberRule.title(name: widget.person.firstName),
              ),
            ),
            bottomNavigationBar: switch (state) {
              final ServantMemberRuleLoaded loaded when loaded.canSetRule =>
                RuleSaveBar(
                  label: texts.editor.save,
                  isSaving: loaded is ServantMemberRuleSaving,
                  error: loaded.ruleSaveError?.inRuleSaveWords(
                    addsQuestion: loaded.draft.addsQuestionTo(
                      loaded.savedWeek,
                    ),
                    where: texts.saveFailed.withMember,
                    week: loaded.draft,
                  ),
                  onSave: () => unawaited(_save()),
                ),
              _ => null,
            },
            body: AnimatedSwitcher(
              duration: switchDuration,
              switchInCurve: Easing.standard,
              switchOutCurve: Easing.standard,
              child: switch (state) {
                ServantMemberRuleLoading() => const NotebookSkeleton.page(
                  key: ServantMemberRuleScreenKeys.loading,
                  shape: NotebookSkeletonShape.rule,
                ),
                ServantMemberRuleComingSoon() =>
                  CoreStatusView.followUpComingSoon(
                    key: ServantMemberRuleScreenKeys.comingSoon,
                  ),
                ServantMemberRuleLoadFailed(:final error) =>
                  CoreStatusView.retryableError(
                    key: ServantMemberRuleScreenKeys.loadFailed,
                    title: texts.memberRule.loadFailed,
                    message: error.userMessage,
                    onRetry: () => unawaited(_cubit.loadRule()),
                  ),
                final ServantMemberRuleLoaded loaded => ServantMemberRuleView(
                  key: ServantMemberRuleScreenKeys.content,
                  state: loaded,
                  displayName: widget.person.displayName,
                  knownCohorts: _knownCohorts,
                  canAddItems: ref
                      .read(featureFlagsRepoProvider)
                      .enableSpiritualNotebookGroupRules,
                  locksVerses: !ref
                      .read(spiritualNotebookBootstrapCubitProvider)
                      .state
                      .hasRuleVersesWith(ref.read(featureFlagsRepoProvider)),
                  problemKey: _problemKey,
                  onStandingQuestions: _questions == null
                      ? null
                      : () => unawaited(_openStandingQuestions(loaded)),
                ),
              },
            ),
          ),
        ),
      ),
    );
  }

  void _reportOutcome(BuildContext context, ServantMemberRuleState state) {
    final message = switch (state) {
      ServantMemberRuleSaved() => Translations.of(
        context,
      ).notebookRules.memberRule.saved,
      ServantMemberRuleSaveFailed(
        ruleSaveError: final CoreForbiddenException error,
      ) =>
        error.ruleOrLevelSaveErrorInWords,
      _ => null,
    };
    if (state.isRefused) {
      unawaited(
        ref.read(spiritualNotebookBootstrapCubitProvider).load(force: true),
      );
    }
    if (message == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, key: ServantMemberRuleScreenKeys.outcome),
      ),
    );
  }

  Future<void> _save() async {
    await _cubit.saveRule();
    if (_cubit.state is ServantMemberRuleSaveBlocked) {
      await _problemKey.bringIntoView();
    }
  }

  Future<void> _openStandingQuestions(ServantMemberRuleLoaded loaded) async {
    // A pushed route is not seen in the same frame, so a flag holds it.
    if (_isOnStandingQuestions || !context.isCurrentRoute) return;
    _isOnStandingQuestions = true;
    try {
      final changes = await StandingQuestionsRoute(
        saved: loaded.savedWeek,
        week: loaded.draft,
        locked: loaded.rule.groupEntries,
        knownCohorts: _knownCohorts,
        oldAnswers: OldAnswersNotes(
          weekBeforeChange: loaded.weekBeforeChange,
          from: loaded.firstDay,
          today: loaded.today,
        ),
      ).pushForResult<StandingQuestionsChanges>(context);
      if (changes != null) _cubit.takeQuestions(changes);
    } finally {
      _isOnStandingQuestions = false;
    }
  }

  @override
  void dispose() {
    unawaited(_cubit.close());
    unawaited(_questions?.close());

    super.dispose();
  }
}

abstract final class ServantMemberRuleScreenKeys extends WidgetKeys {
  static const Key loading = ValueKey((ServantMemberRuleScreenKeys, #loading));
  static const Key comingSoon = ValueKey(
    (ServantMemberRuleScreenKeys, #comingSoon),
  );
  static const Key loadFailed = ValueKey(
    (ServantMemberRuleScreenKeys, #loadFailed),
  );
  static const Key content = ValueKey((ServantMemberRuleScreenKeys, #content));
  static const Key header = ValueKey((ServantMemberRuleScreenKeys, #header));
  static const Key groupItems = ValueKey(
    (ServantMemberRuleScreenKeys, #groupItems),
  );
  static const Key comingRule = ValueKey(
    (ServantMemberRuleScreenKeys, #comingRule),
  );
  static const Key ownRuleTakesOver = ValueKey(
    (ServantMemberRuleScreenKeys, #ownRuleTakesOver),
  );
  static const Key editor = ValueKey((ServantMemberRuleScreenKeys, #editor));
  static const Key addItem = ValueKey(
    (ServantMemberRuleScreenKeys, #addItem),
  );
  static const Key ownItems = ValueKey((
    ServantMemberRuleScreenKeys,
    #ownItems,
  ));
  static const Key readOnlyRule = ValueKey(
    (ServantMemberRuleScreenKeys, #readOnlyRule),
  );
  static const Key versesOutsideDates = ValueKey(
    (ServantMemberRuleScreenKeys, #versesOutsideDates),
  );
  static const Key outcome = ValueKey((ServantMemberRuleScreenKeys, #outcome));
}
