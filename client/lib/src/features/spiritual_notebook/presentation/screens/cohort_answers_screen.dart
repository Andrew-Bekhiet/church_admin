import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class CohortAnswersScreen extends StatefulWidget {
  final CoreCohort cohort;
  final CohortQuestion question;

  const CohortAnswersScreen({
    required this.cohort,
    required this.question,
    super.key,
  });

  @override
  State<CohortAnswersScreen> createState() => _CohortAnswersScreenState();
}

class _CohortAnswersScreenState extends State<CohortAnswersScreen> {
  late final CohortAnswersCubit _cubit = CohortAnswersCubit(
    cohortId: widget.cohort.id,
    question: widget.question,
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
      appBar: AppBar(title: const Text('الإجابات')),
      body: BlocBuilder<CohortAnswersCubit, CohortAnswersState>(
        bloc: _cubit,
        builder: (context, state) {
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
              itemBuilder: (context, index) {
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
        : 'اسمه مش متاح';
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
