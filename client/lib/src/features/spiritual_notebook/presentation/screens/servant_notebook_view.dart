import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The servant's own notebook once his profile is known: one state of
/// [ServantNotebookScreen].
class ServantNotebookView extends StatefulWidget {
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
  State<ServantNotebookView> createState() => _ServantNotebookViewState();
}

class _ServantNotebookViewState extends State<ServantNotebookView> {
  final _waiting = WaitingAnswersCubit();
  DayView? _waitingFor;
  bool _isOpeningQuestion = false;

  @override
  void initState() {
    super.initState();
    _findWaitingIfDayChanged(context.read<ServantNotebookCubit>().state);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ServantNotebookCubit>();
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
          onOpenOwnRule: () => ServantOwnRuleRoute(
            profileId: profile.id,
            displayName: profile.displayName,
          ).push(context),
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
              title: 'تعذر تحميل النوتة',
              message: error.userMessage,
              onRetry: () => unawaited(cubit.refresh()),
            ),
          final ServantNotebookLoaded loaded =>
            BlocBuilder<WaitingAnswersCubit, Set<String>>(
              bloc: _waiting,
              builder: (context, waiting) => ServantNotebookContent(
                state: loaded,
                tree: treeMapping.inputOf(loaded.dayView.progress.tree),
                levelName:
                    program?.levels.nameForLevel(
                      loaded.dayView.progress.level,
                    ) ??
                    'المستوى '
                        '${loaded.dayView.progress.level.inArabicDigits}',
                onLoadDay: cubit.sendQueuedMarksThenLoadDay,
                onMarkItem: (itemKey, value) => unawaited(
                  cubit.markItem(itemKey: itemKey, value: value),
                ),
                onRecordSacrament: (kind) =>
                    unawaited(cubit.recordSacrament(kind)),
                onOpenProgress: widget.onOpenProgress,
                waitingQuestions: waiting,
                onOpenQuestion: widget.answersQuestions
                    ? (item) => unawaited(_answerThenRefresh(loaded, item))
                    : null,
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

  Future<void> _answerThenRefresh(
    ServantNotebookLoaded loaded,
    DayItem item,
  ) async {
    if (_isOpeningQuestion) return;
    _isOpeningQuestion = true;
    final cubit = context.read<ServantNotebookCubit>();
    DayView? saved;
    try {
      saved = await AnswerQuestionRoute(
        profileId: widget.profile.id,
        question: QuestionToAnswer.of(loaded.dayView, item),
      ).pushForResult<DayView>(context);
    } finally {
      _isOpeningQuestion = false;
    }
    if (!mounted || cubit.isClosed) return;
    // Drawn before it loads again, so a failed loading keeps the saved day.
    if (saved case final day?) cubit.showDay(day, itemKey: item.key);
    if (cubit.state case ServantNotebookLoaded(:final dayView)) {
      _findWaiting(dayView);
    }
    await cubit.refresh();
  }

  @override
  void dispose() {
    unawaited(_waiting.close());

    super.dispose();
  }
}
