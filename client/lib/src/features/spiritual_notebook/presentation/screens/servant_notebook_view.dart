import 'dart:async';

import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/pending_actions_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_notebook_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_notebook_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/waiting_answers_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_profile.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/program_catalog.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/progress_snapshot.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/question_to_answer.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/sacrament_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_notebook_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/core_api_exception_user_message.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/core_tree_mapping.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/notebook_skeleton_shape.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/program_levels_def_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/servant_notice_message.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/core_status_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/notebook_skeleton.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_notebook_app_bar.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_notebook_content.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The servant's own notebook once his profile is known: one state of
/// [ServantNotebookScreen].
class ServantNotebookView extends ConsumerStatefulWidget {
  final CoreProfile profile;
  final ProgramCatalog? program;

  /// Whether the title still shows «بيتا».
  final bool isBeta;
  final ValueChanged<ProgressSnapshot> onOpenProgress;

  /// Whether the day's questions show and open.
  final bool answersQuestions;

  const ServantNotebookView({
    required this.profile,
    required this.isBeta,
    required this.onOpenProgress,
    required this.answersQuestions,
    this.program,
    super.key,
  });

  @override
  ConsumerState<ServantNotebookView> createState() =>
      _ServantNotebookViewState();
}

class _ServantNotebookViewState extends ConsumerState<ServantNotebookView> {
  late final _waiting = WaitingAnswersCubit(
    drafts: ref.read(answerDraftStoreProvider),
  );
  final _pending = PendingActionsCubit();
  DayView? _waitingFor;
  bool _isAway = false;

  @override
  void initState() {
    super.initState();
    _findWaitingIfDayChanged(context.read<ServantNotebookCubit>().state);
  }

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);
    final cubit = context.read<ServantNotebookCubit>();
    final waitingAnswers = _waiting;
    final profile = widget.profile;
    final program = widget.program;
    final treeMapping = CoreTreeMapping(
      stages: program?.treeStages ?? const [],
    );

    return BlocConsumer<ServantNotebookCubit, ServantNotebookState>(
      listener: (context, state) {
        _findWaitingIfDayChanged(state);
        if (state case ServantNotebookNotified(:final notice)) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(notice.message)));
        }
      },
      builder: (context, state) => Scaffold(
        appBar: ServantNotebookAppBar(
          isBeta: widget.isBeta,
          onOpenOwnRule: () => unawaited(
            _openThenReadAgain(
              ServantOwnRuleRoute(
                profileId: profile.id,
                displayName: profile.displayName,
              ),
            ),
          ),
          onOpenOwnAnswers: widget.answersQuestions
              ? () => unawaited(
                  _openThenReadAgain(OwnAnswersRoute(profileId: profile.id)),
                )
              : null,
          onOpenMedals: () =>
              ServantOwnMedalsRoute(profileId: profile.id).push(context),
          onOpenAccount: () => const ServantAccountRoute().push(context),
        ),
        body: switch (state) {
          ServantNotebookLoading() => const NotebookSkeleton.page(
            key: ServantNotebookScreenKeys.loading,
            shape: NotebookSkeletonShape.notebook,
          ),
          ServantNotebookFeatureDisabled() => const SizedBox.shrink(),
          ServantNotebookLoadFailed(:final error) =>
            CoreStatusView.retryableError(
              key: ServantNotebookScreenKeys.loadFailed,
              title: texts.notebookDay.screen.loadFailed,
              message: error.userMessage,
              onRetry: () => unawaited(cubit.refresh()),
            ),
          final ServantNotebookLoaded loaded =>
            BlocBuilder<WaitingAnswersCubit, Set<String>>(
              bloc: waitingAnswers,
              builder: (_, waiting) =>
                  BlocBuilder<PendingActionsCubit, Set<Object>>(
                    bloc: _pending,
                    builder: (_, pending) => ServantNotebookContent(
                      recording: pending.whereType<SacramentKind>().firstOrNull,
                      state: loaded,
                      tree: treeMapping.inputOf(loaded.dayView.progress.tree),
                      levelName:
                          program?.levels.levelNameIn(
                            texts,
                            loaded.dayView.progress.level,
                          ) ??
                          texts.notebook.level(
                            level: loaded.dayView.progress.level,
                          ),
                      onLoadDay: cubit.sendQueuedMarksThenLoadDay,
                      onMarkItem: (itemKey, value) => unawaited(
                        cubit.markItem(itemKey: itemKey, value: value),
                      ),
                      onRecordSacrament: (kind) => unawaited(
                        _pending.run(kind, () => cubit.recordSacrament(kind)),
                      ),
                      onOpenProgress: widget.onOpenProgress,
                      waitingQuestions: waiting,
                      onOpenQuestion: widget.answersQuestions
                          ? (item) => unawaited(_openQuestion(loaded, item))
                          : null,
                    ),
                  ),
            ),
        },
      ),
    );
  }

  void _findWaitingIfDayChanged(ServantNotebookState state) {
    if (!widget.answersQuestions ||
        state is! ServantNotebookLoaded ||
        state.dayView == _waitingFor) {
      return;
    }
    _findWaiting(state.dayView);
  }

  void _findWaiting(DayView day) {
    _waitingFor = day;
    unawaited(_waiting.dropSavedDraftsThenLoad(widget.profile.id, day));
  }

  Future<void> _openQuestion(ServantNotebookLoaded loaded, DayItem item) async {
    if (_isAway) return;
    _isAway = true;
    final cubit = context.read<ServantNotebookCubit>();
    DayView? saved;
    try {
      saved = await AnswerQuestionRoute(
        profileId: widget.profile.id,
        question: QuestionToAnswer.of(loaded.dayView, item),
      ).pushForResult<DayView>(context);
    } finally {
      _isAway = false;
    }
    if (!mounted || cubit.isClosed) return;
    // Drawn before it loads again, so a failed loading keeps the saved day.
    if (saved case final day?) cubit.showDay(day, itemKey: item.key);
    await _readAgain(cubit);
  }

  // Opens a page that can change what the day holds.
  Future<void> _openThenReadAgain(AppRoute route) async {
    if (_isAway) return;
    _isAway = true;
    final cubit = context.read<ServantNotebookCubit>();
    try {
      await route.pushForResult<void>(context);
    } finally {
      _isAway = false;
    }
    if (mounted && !cubit.isClosed) await _readAgain(cubit);
  }

  Future<void> _readAgain(ServantNotebookCubit cubit) async {
    _waitingFor = null;
    _findWaitingIfDayChanged(cubit.state);
    await cubit.refresh();
  }

  @override
  void dispose() {
    unawaited(_waiting.close());
    unawaited(_pending.close());

    super.dispose();
  }
}
