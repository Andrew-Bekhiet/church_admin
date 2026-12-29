import 'dart:async';

import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/person_answers_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/person_answers_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/resolved_person_info.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/core_api_exception_user_message.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/notebook_skeleton_shape.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/core_status_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/followed_answer_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/notebook_skeleton.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/scroll_when_too_tall.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_progress_button_label.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class PersonAnswersScreen extends StatefulWidget {
  final ResolvedPersonInfo person;

  /// Owned by the page before, so that what either reads, both show.
  final PersonAnswersCubit answers;

  const PersonAnswersScreen({
    required this.person,
    required this.answers,
    super.key,
  });

  @override
  State<PersonAnswersScreen> createState() => _PersonAnswersScreenState();
}

class _PersonAnswersScreenState extends State<PersonAnswersScreen> {
  @override
  void initState() {
    super.initState();
    unawaited(widget.answers.load());
  }

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);
    final person = widget.person;
    final hasNoName =
        person.displayName == person.personRef ||
        person.displayName == ResolvedPersonInfo.coreOnlyFallbackName;

    final cubit = widget.answers;
    final screen = Scaffold(
      appBar: AppBar(
        title: Text(
          hasNoName
              ? texts.notebookAnswers.person.title
              : texts.notebookAnswers.person.titleOf(name: person.firstName),
        ),
      ),
      body: BlocConsumer<PersonAnswersCubit, PersonAnswersState>(
        listener: (context, state) {
          if (state case PersonAnswersReloadFailed(:final error)) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  error.userMessage,
                  key: PersonAnswersScreenKeys.reloadError,
                ),
              ),
            );
          }
        },
        builder: (_, state) => RefreshIndicator(
          key: PersonAnswersScreenKeys.refresh,
          onRefresh: cubit.reload,
          child: switch (state) {
            PersonAnswersLoading() => const NotebookSkeleton.page(
              shape: NotebookSkeletonShape.cards,
            ),
            final PersonAnswersLoadFailed failed => ScrollWhenTooTall(
              child: CoreStatusView(
                icon: Symbols.error_outline,
                title: texts.notebookAnswers.cohort.loadFailed,
                subtitle: failed.error.userMessage,
                actionLabel: failed.canRetry
                    ? texts.notebook.actions.retry
                    : null,
                onAction: () => unawaited(cubit.load()),
                isActionInProgress: failed is PersonAnswersRetrying,
              ),
            ),
            PersonAnswersHidden() => ScrollWhenTooTall(
              child: CoreStatusView(
                key: PersonAnswersScreenKeys.off,
                icon: Symbols.visibility_off,
                title: texts.notebookAnswers.question.offTitle,
                subtitle: texts.notebookAnswers.question.offHint,
              ),
            ),
            PersonAnswersLoaded(hasNoAnswers: true) => ScrollWhenTooTall(
              child: CoreStatusView(
                key: PersonAnswersScreenKeys.empty,
                icon: Symbols.edit_note,
                title: texts.notebookAnswers.person.emptyTitle,
                subtitle: texts.notebookAnswers.person.emptyHint,
              ),
            ),
            final PersonAnswersLoaded loaded => ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsetsDirectional.all(16),
              itemCount:
                  loaded.answers.length + (loaded.nextCursor == null ? 0 : 1),
              separatorBuilder: (_, _) => const Divider(height: 24),
              itemBuilder: (_, index) {
                if (index < loaded.answers.length) {
                  final answer = loaded.answers[index];

                  return FollowedAnswerCard(
                    key: PersonAnswersScreenKeys.answerFor(
                      answer.day,
                      answer.itemKey,
                    ),
                    answer: answer,
                  );
                }

                return Column(
                  children: [
                    if (loaded case PersonAnswersMoreFailed(:final error))
                      Text(
                        error.userMessage,
                        key: PersonAnswersScreenKeys.moreError,
                        textAlign: TextAlign.center,
                      ),
                    TextButton(
                      key: PersonAnswersScreenKeys.more,
                      onPressed: loaded.isReading
                          ? null
                          : () => unawaited(cubit.loadMore()),
                      child: ServantProgressButtonLabel.keepingSize(
                        label: texts.notebook.actions.more,
                        isInProgress: loaded is PersonAnswersLoadingMore,
                        progressKey: PersonAnswersScreenKeys.moreProgress,
                      ),
                    ),
                  ],
                );
              },
            ),
          },
        ),
      ),
    );

    return BlocProvider.value(value: cubit, child: screen);
  }
}

abstract final class PersonAnswersScreenKeys extends WidgetKeys {
  static const Key refresh = ValueKey((PersonAnswersScreenKeys, #refresh));
  static const Key off = ValueKey((PersonAnswersScreenKeys, #off));
  static const Key empty = ValueKey((PersonAnswersScreenKeys, #empty));
  static const Key more = ValueKey((PersonAnswersScreenKeys, #more));
  static const Key moreError = ValueKey((PersonAnswersScreenKeys, #moreError));
  static const Key moreProgress = ValueKey(
    (PersonAnswersScreenKeys, #moreProgress),
  );
  static const Key reloadError = ValueKey(
    (PersonAnswersScreenKeys, #reloadError),
  );

  static Key answerFor(String day, String itemKey) =>
      ValueKey((PersonAnswersScreenKeys, #answerFor, day, itemKey));
}
