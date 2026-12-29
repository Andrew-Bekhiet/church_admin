import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class StandingQuestionsScreen extends StatefulWidget {
  /// The rule's week as saved, and as the editor has it.
  final RuleWeek saved;
  final RuleWeek week;

  /// What classes' and services' rules put in his: not switched here.
  final List<HeldRuleEntry> locked;

  final List<CoreCohort> knownCohorts;
  final OldAnswersNotes oldAnswers;

  final ValueChanged<StandingQuestionsChanges> onDone;

  const StandingQuestionsScreen({
    required this.saved,
    required this.week,
    required this.onDone,
    required this.oldAnswers,
    this.locked = const [],
    this.knownCohorts = const [],
    super.key,
  });

  @override
  State<StandingQuestionsScreen> createState() =>
      _StandingQuestionsScreenState();
}

class _StandingQuestionsScreenState extends State<StandingQuestionsScreen> {
  late final StandingQuestionsCubit _cubit = StandingQuestionsCubit(
    saved: widget.saved,
    week: widget.week,
  );
  final RuleQuestionsCubit _catalog = RuleQuestionsCubit();
  final Map<String, GlobalKey> _cards = {};

  @override
  void initState() {
    super.initState();
    unawaited(_catalog.load());
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<StandingQuestionsCubit, StandingQuestionsState>(
        bloc: _cubit,
        builder: (context, state) => UnsavedChangesGuard(
          hasUnsavedChanges: state.hasUnsavedChanges,
          isSaving: false,
          words: LeavingWords.ruleEditor(isSaving: false),
          child: Scaffold(
            appBar: AppBar(title: const Text('الأسئلة الثابتة')),
            bottomNavigationBar: Material(
              color: ColorScheme.of(context).surfaceContainerLowest,
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  child: FilledButton(
                    key: StandingQuestionsScreenKeys.done,
                    style: SpiritualNotebookColors.of(context)
                        .submitButtonStyle,
                    onPressed: _finish,
                    child: const Text('تمام'),
                  ),
                ),
              ),
            ),
            body: BlocBuilder<RuleQuestionsCubit, RuleQuestionsState>(
              bloc: _catalog,
              builder: (context, read) => switch (read) {
                RuleQuestionsLoading() => const NotebookSkeleton.page(
                  shape: NotebookSkeletonShape.rule,
                ),
                RuleQuestionsLoadFailed(:final error) =>
                  CoreStatusView.retryableError(
                    key: StandingQuestionsScreenKeys.loadFailed,
                    title: 'تعذر تحميل الأسئلة',
                    message: error.userMessage,
                    onRetry: () => unawaited(_catalog.load()),
                  ),
                RuleQuestionsLoaded(:final catalog) => StandingQuestionsView(
                  questions: catalog.standing,
                  state: state,
                  cubit: _cubit,
                  lockedInWords: {
                    for (final entry in widget.locked)
                      entry.item.key: entry.lockedInWords(
                        known: widget.knownCohorts,
                      ),
                  },
                  oldAnswers: widget.oldAnswers,
                  cards: _cards,
                  onWrite: () => unawaited(_write()),
                ),
              },
            ),
          ),
        ),
      );

  Future<void> _write() async {
    if (!context.isCurrentRoute) return;
    final written = await QuestionSheet.showNew(
      context,
      suggestions: (onChosen) =>
          RuleSuggestions(questions: _catalog, onChosen: onChosen),
    );
    if (written != null && mounted) _cubit.addWritten(written);
  }

  void _finish() {
    final state = _cubit.state;
    if (state.withoutDays.firstOrNull case final key?) {
      unawaited(_cards[key]?.bringIntoView());

      return;
    }
    widget.onDone(state.changes);
  }

  @override
  void dispose() {
    unawaited(_cubit.close());
    unawaited(_catalog.close());

    super.dispose();
  }
}

abstract final class StandingQuestionsScreenKeys extends WidgetKeys {
  static const Key done = ValueKey((StandingQuestionsScreenKeys, #done));
  static const Key writeOwn = ValueKey(
    (StandingQuestionsScreenKeys, #writeOwn),
  );
  static const Key loadFailed = ValueKey(
    (StandingQuestionsScreenKeys, #loadFailed),
  );

  static const Key noneOffered = ValueKey(
    (StandingQuestionsScreenKeys, #noneOffered),
  );
}
