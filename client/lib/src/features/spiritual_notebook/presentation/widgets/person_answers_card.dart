import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/person_answers_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/notebook_skeleton_shape.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/followed_answer_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/notebook_skeleton.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_section_title.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_progress_button_label.dart';
import 'package:material_ui/material_ui.dart';

/// The last answers of a member on his page: their shape while they are read,
/// and no room at all while questions are off.
class PersonAnswersCard extends StatelessWidget {
  final PersonAnswersState state;
  final VoidCallback onRetry;
  final VoidCallback onOpenAll;

  const PersonAnswersCard({
    required this.state,
    required this.onRetry,
    required this.onOpenAll,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);

    return switch (state) {
      final PersonAnswersLoadFailed failed => Card.outlined(
        key: PersonAnswersCardKeys.self,
        color: ColorScheme.of(context).surfaceContainerLowest,
        child: Padding(
          padding: const EdgeInsetsDirectional.all(14),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            children: [
              Text(
                texts.notebookAnswers.person.loadFailed,
                key: PersonAnswersCardKeys.note,
              ),
              if (failed.canRetry)
                TextButton(
                  key: PersonAnswersCardKeys.retry,
                  onPressed: failed is PersonAnswersRetrying ? null : onRetry,
                  child: ServantProgressButtonLabel.keepingSize(
                    label: texts.notebook.actions.retry,
                    isInProgress: failed is PersonAnswersRetrying,
                    progressKey: PersonAnswersCardKeys.retryProgress,
                  ),
                ),
            ],
          ),
        ),
      ),
      final PersonAnswersLoaded loaded => Card.outlined(
        key: PersonAnswersCardKeys.self,
        color: ColorScheme.of(context).surfaceContainerLowest,
        child: Padding(
          padding: const EdgeInsetsDirectional.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              RuleSectionTitle(
                title: texts.notebookAnswers.person.title,
                trailing: loaded.hasNoAnswers
                    ? null
                    : TextButton(
                        key: PersonAnswersCardKeys.all,
                        onPressed: onOpenAll,
                        child: Text(texts.notebookAnswers.person.all),
                      ),
              ),
              if (loaded.lastWithWords.isEmpty)
                Text(
                  loaded.hasNoAnswers
                      ? texts.notebookAnswers.person.noAnswers
                      : texts.notebookAnswers.person.noWordsShown,
                  key: PersonAnswersCardKeys.note,
                ),
              for (final answer in loaded.lastWithWords)
                FollowedAnswerCard(
                  key: PersonAnswersCardKeys.answerFor(
                    answer.day,
                    answer.itemKey,
                  ),
                  answer: answer,
                ),
            ],
          ),
        ),
      ),
      PersonAnswersLoading() => const NotebookSkeleton(
        key: PersonAnswersCardKeys.loading,
        shape: NotebookSkeletonShape.answers,
      ),
      PersonAnswersHidden() => const SizedBox.shrink(),
    };
  }
}

abstract final class PersonAnswersCardKeys extends WidgetKeys {
  static const Key self = ValueKey((PersonAnswersCardKeys, #self));
  static const Key loading = ValueKey((PersonAnswersCardKeys, #loading));
  static const Key retryProgress = ValueKey(
    (PersonAnswersCardKeys, #retryProgress),
  );
  static const Key all = ValueKey((PersonAnswersCardKeys, #all));
  static const Key note = ValueKey((PersonAnswersCardKeys, #note));
  static const Key retry = ValueKey((PersonAnswersCardKeys, #retry));

  static Key answerFor(String day, String itemKey) =>
      ValueKey((PersonAnswersCardKeys, #answerFor, day, itemKey));
}
