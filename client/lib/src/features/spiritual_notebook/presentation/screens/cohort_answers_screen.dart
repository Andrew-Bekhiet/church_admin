import 'dart:async';

import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/cohort_answers_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/cohort_answers_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_question.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/followed_answer.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/resolved_person_info.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/cohort_answers_header_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/followed_answer_text.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class CohortAnswersScreen extends ConsumerStatefulWidget {
  final CoreCohort cohort;
  final CohortQuestion question;

  const CohortAnswersScreen({
    required this.cohort,
    required this.question,
    super.key,
  });

  @override
  ConsumerState<CohortAnswersScreen> createState() =>
      _CohortAnswersScreenState();
}

class _CohortAnswersScreenState extends ConsumerState<CohortAnswersScreen> {
  late final CohortAnswersCubit _cubit = CohortAnswersCubit(
    cohortId: widget.cohort.id,
    question: widget.question,
    questionsApi: ref.read(coreQuestionsApiProvider),
    resolver: ref.read(personDirectoryResolverProvider),
  );

  @override
  void initState() {
    super.initState();
    unawaited(_cubit.load());
  }

  @override
  Widget build(BuildContext context) {
    final questionText = widget.question.question.text;

    return Scaffold(
      appBar: AppBar(
        title: Text(Translations.of(context).notebookAnswers.cohort.title),
      ),
      body: BlocBuilder<CohortAnswersCubit, CohortAnswersState>(
        bloc: _cubit,
        builder: (_, state) {
          final items = switch (state) {
            CohortAnswersLoaded(:final answers) => answers.items,
            _ => const <FollowedAnswer>[],
          };

          return RefreshIndicator(
            onRefresh: _cubit.reload,
            child: ListView.builder(
              key: CohortAnswersScreenKeys.list,
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsetsDirectional.all(16),
              itemCount: items.length + 1,
              itemBuilder: (_, index) {
                if (index == 0) {
                  return CohortAnswersHeaderView(
                    questionText: questionText,
                    state: state,
                    hasDayAfter: _cubit.hasDayAfter,
                    onDayBefore: () => unawaited(_cubit.showDayBefore()),
                    onDayAfter: () => unawaited(_cubit.showDayAfter()),
                    onRetry: () => unawaited(_cubit.load()),
                  );
                }
                final answer = items[index - 1];

                return ListTile(
                  key: CohortAnswersScreenKeys.answerFor(answer.personRef),
                  contentPadding: EdgeInsetsDirectional.zero,
                  title: Text(
                    _nameOf(state, answer.personRef),
                    key: CohortAnswersScreenKeys.name,
                  ),
                  subtitle: FollowedAnswerText(
                    answer: answer,
                    questionShown: questionText,
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  String _nameOf(CohortAnswersState state, String personRef) {
    final known = switch (state) {
      CohortAnswersLoaded(:final names) => names[personRef],
      _ => null,
    };
    if (known != null) return known;

    return personRef.startsWith(ResolvedPersonInfo.corePersonPrefix)
        ? ResolvedPersonInfo.coreOnlyFallbackName
        : Translations.of(context).notebookAnswers.cohort.nameUnavailable;
  }

  @override
  void dispose() {
    unawaited(_cubit.close());

    super.dispose();
  }
}

abstract final class CohortAnswersScreenKeys extends WidgetKeys {
  static const Key list = ValueKey((CohortAnswersScreenKeys, #list));
  static const Key counts = ValueKey((CohortAnswersScreenKeys, #counts));
  static const Key loadFailed = ValueKey(
    (CohortAnswersScreenKeys, #loadFailed),
  );
  static const Key name = ValueKey((CohortAnswersScreenKeys, #name));

  static Key answerFor(String personRef) =>
      ValueKey((CohortAnswersScreenKeys, #answerFor, personRef));
}
