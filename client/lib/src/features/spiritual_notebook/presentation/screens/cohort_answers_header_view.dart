import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/cohort_answers_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_counts.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/cohort_answers_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/cairo_day_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/core_api_exception_user_message.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/notebook_skeleton_shape.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/cohort_answers_day_bar.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/core_status_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/notebook_skeleton.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class CohortAnswersHeaderView extends StatelessWidget {
  final String questionText;
  final CohortAnswersState state;
  final bool hasDayAfter;
  final VoidCallback onDayBefore;
  final VoidCallback onDayAfter;
  final VoidCallback onRetry;

  const CohortAnswersHeaderView({
    required this.questionText,
    required this.state,
    required this.hasDayAfter,
    required this.onDayBefore,
    required this.onDayAfter,
    required this.onRetry,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Text(questionText, style: TextTheme.of(context).titleLarge),
        CohortAnswersDayBar(
          dayName: state.day.nameIn(texts, CairoDay.today()),
          onDayBefore: onDayBefore,
          onDayAfter: hasDayAfter ? onDayAfter : null,
        ),
        switch (state) {
          CohortAnswersLoading() => const NotebookSkeleton(
            shape: NotebookSkeletonShape.rows,
          ),
          final CohortAnswersLoadFailed failed => CoreStatusView(
            key: CohortAnswersScreenKeys.loadFailed,
            icon: Symbols.error_outline,
            title: texts.notebookAnswers.cohort.loadFailed,
            subtitle: switch (failed.error) {
              CoreNotFoundException() =>
                texts.notebookAnswers.cohort.questionLeftRule,
              final error => error.userMessage,
            },
            actionLabel: failed.canRetry ? texts.notebook.actions.retry : null,
            onAction: failed.canRetry ? onRetry : null,
          ),
          CohortAnswersLoaded(:final answers) => Text(
            _countsInWords(answers.counts),
            key: CohortAnswersScreenKeys.counts,
            textAlign: TextAlign.center,
          ),
        },
      ],
    );
  }

  String _countsInWords(AnswerCounts counts) {
    final texts = t.notebookAnswers.cohort;

    return [
      texts.answered(count: counts.answered),
      texts.shownToYou(count: counts.shared),
      texts.notYet(count: counts.notYet),
    ].join(t.notebook.listSeparator);
  }
}
