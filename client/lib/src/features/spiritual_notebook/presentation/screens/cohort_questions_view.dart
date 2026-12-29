import 'dart:async';

import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/cohort_questions_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/cohort_questions_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_visibility.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_question.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/core_api_exception_user_message.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/notebook_skeleton_shape.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/core_status_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/notebook_skeleton.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/scroll_when_too_tall.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class CohortQuestionsView extends ConsumerStatefulWidget {
  final CoreCohort cohort;

  const CohortQuestionsView({required this.cohort, super.key});

  @override
  ConsumerState<CohortQuestionsView> createState() =>
      _CohortQuestionsViewState();
}

class _CohortQuestionsViewState extends ConsumerState<CohortQuestionsView> {
  late final CohortQuestionsCubit _cubit = CohortQuestionsCubit(
    questionsApi: ref.read(coreQuestionsApiProvider),
  );
  bool _isAnswersOpen = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void didUpdateWidget(CohortQuestionsView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.cohort.id != oldWidget.cohort.id) unawaited(_load());
  }

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);

    return BlocBuilder<CohortQuestionsCubit, CohortQuestionsState>(
      // Another cohort starts from the cubit's state now, not the last built.
      key: ValueKey(widget.cohort.id),
      bloc: _cubit,
      builder: (_, state) => switch (state) {
        CohortQuestionsLoading() => const NotebookSkeleton.page(
          shape: NotebookSkeletonShape.cards,
        ),
        CohortQuestionsFeatureDisabled() => ScrollWhenTooTall(
          child: CoreStatusView(
            key: CohortQuestionsViewKeys.off,
            icon: Symbols.visibility_off,
            title: texts.notebookAnswers.question.offTitle,
            subtitle: texts.notebookAnswers.question.offHint,
          ),
        ),
        CohortQuestionsLoadFailed(error: CoreForbiddenException()) =>
          ScrollWhenTooTall(
            child: CoreStatusView(
              key: CohortQuestionsViewKeys.forbidden,
              icon: Symbols.visibility_off,
              title: texts.notebookAnswers.cohort.forbiddenTitle,
              subtitle: texts.notebookAnswers.cohort.forbiddenHint,
            ),
          ),
        CohortQuestionsLoadFailed(:final error) => ScrollWhenTooTall(
          child: CoreStatusView.retryableError(
            title: texts.notebookAnswers.question.loadFailed,
            message: error.userMessage,
            onRetry: () => unawaited(_load()),
          ),
        ),
        CohortQuestionsLoaded(questions: []) => ScrollWhenTooTall(
          child: CoreStatusView(
            key: CohortQuestionsViewKeys.empty,
            icon: Symbols.psychology_alt,
            title: texts.notebookAnswers.cohort.noQuestionsTitle,
            subtitle: texts.notebookAnswers.cohort.noQuestionsHint,
          ),
        ),
        CohortQuestionsLoaded(:final questions) => ListView.separated(
          padding: const EdgeInsetsDirectional.all(16),
          itemCount: questions.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final question = questions[index];

            return Card.outlined(
              margin: EdgeInsets.zero,
              color: ColorScheme.of(context).surfaceContainerLowest,
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                key: CohortQuestionsViewKeys.questionFor(question.key),
                title: Text(
                  question.question.text,
                  key: CohortQuestionsViewKeys.textFor(question.key),
                ),
                subtitle: Text(
                  key: CohortQuestionsViewKeys.lineFor(question.key),
                  [
                    switch (question.question.visibility) {
                      AnswerVisibility.shared =>
                        texts.notebookAnswers.cohort.answersShown,
                      AnswerVisibility.private =>
                        texts.notebookAnswers.cohort.onlyWhoAnswered,
                    },
                    question.cohortName,
                  ].join(texts.notebook.listSeparator),
                ),
                trailing: const Icon(Symbols.chevron_forward),
                onTap: () => unawaited(_openAnswers(question)),
              ),
            );
          },
        ),
      },
    );
  }

  Future<void> _load() => _cubit.load(widget.cohort);

  Future<void> _openAnswers(CohortQuestion question) async {
    if (_isAnswersOpen) return;
    _isAnswersOpen = true;
    try {
      await CohortAnswersRoute(
        cohort: widget.cohort,
        question: question,
      ).pushForResult<void>(context);
    } finally {
      _isAnswersOpen = false;
    }
  }

  @override
  void dispose() {
    unawaited(_cubit.close());

    super.dispose();
  }
}

abstract final class CohortQuestionsViewKeys extends WidgetKeys {
  static const Key empty = ValueKey((CohortQuestionsViewKeys, #empty));
  static const Key off = ValueKey((CohortQuestionsViewKeys, #off));
  static const Key forbidden = ValueKey((CohortQuestionsViewKeys, #forbidden));

  static Key textFor(String itemKey) =>
      ValueKey((CohortQuestionsViewKeys, #textFor, itemKey));
  static Key lineFor(String itemKey) =>
      ValueKey((CohortQuestionsViewKeys, #lineFor, itemKey));
  static Key questionFor(String itemKey) =>
      ValueKey((CohortQuestionsViewKeys, #questionFor, itemKey));
}
