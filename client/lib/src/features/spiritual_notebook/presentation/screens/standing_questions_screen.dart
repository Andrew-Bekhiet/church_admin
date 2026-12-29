import 'dart:async';

import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/core/utils/current_route.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/rule_questions_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/rule_questions_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/standing_questions_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/standing_questions_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_entry.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_week.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/standing_questions_changes.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/rule_suggestions.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/standing_questions_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/theme/spiritual_notebook_colors.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/bring_into_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/core_api_exception_user_message.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/held_rule_entry_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/leaving_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/notebook_skeleton_shape.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/old_answers_notes.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/core_status_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/notebook_skeleton.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/question_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/unsaved_changes_guard.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class StandingQuestionsScreen extends ConsumerStatefulWidget {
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
  ConsumerState<StandingQuestionsScreen> createState() =>
      _StandingQuestionsScreenState();
}

class _StandingQuestionsScreenState
    extends ConsumerState<StandingQuestionsScreen> {
  late final StandingQuestionsCubit _cubit = StandingQuestionsCubit(
    saved: widget.saved,
    week: widget.week,
  );
  late final RuleQuestionsCubit _catalog = RuleQuestionsCubit(
    questionsApi: ref.read(coreQuestionsApiProvider),
  );
  final Map<String, GlobalKey> _cards = {};

  @override
  void initState() {
    super.initState();
    unawaited(_catalog.load());
  }

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);

    return BlocBuilder<StandingQuestionsCubit, StandingQuestionsState>(
      bloc: _cubit,
      builder: (context, state) => UnsavedChangesGuard(
        hasUnsavedChanges: state.hasUnsavedChanges,
        isSaving: false,
        words: LeavingWords.ruleEditor(isSaving: false),
        child: Scaffold(
          appBar: AppBar(
            title: Text(texts.notebookAnswers.question.standingTitle),
          ),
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
                  style: SpiritualNotebookColors.of(context).submitButtonStyle,
                  onPressed: _finish,
                  child: Text(texts.notebook.actions.done),
                ),
              ),
            ),
          ),
          body: BlocBuilder<RuleQuestionsCubit, RuleQuestionsState>(
            bloc: _catalog,
            builder: (_, read) => switch (read) {
              RuleQuestionsLoading() => const NotebookSkeleton.page(
                shape: NotebookSkeletonShape.rule,
              ),
              RuleQuestionsLoadFailed(:final error) =>
                CoreStatusView.retryableError(
                  key: StandingQuestionsScreenKeys.loadFailed,
                  title: texts.notebookAnswers.question.loadFailed,
                  message: error.userMessage,
                  onRetry: () => unawaited(_catalog.load()),
                ),
              RuleQuestionsLoaded(:final catalog) => StandingQuestionsView(
                questions: catalog.standing,
                state: state,
                cubit: _cubit,
                lockedInWords: {
                  for (final entry in widget.locked)
                    entry.item.key: entry.lockedIn(
                      texts,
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
  }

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
