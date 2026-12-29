import 'dart:async';

import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/core/utils/current_route.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/open_answer_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/open_answer_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/own_answers_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/own_answers_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/question_to_answer.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/own_answers_loaded_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/core_api_exception_user_message.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/notebook_skeleton_shape.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/core_status_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/notebook_skeleton.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/scroll_when_too_tall.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class OwnAnswersScreen extends ConsumerStatefulWidget {
  final String profileId;

  /// Completes once he is back, so what he changed there is read again.
  final Future<void> Function(QuestionToAnswer question) onOpenQuestion;

  const OwnAnswersScreen({
    required this.profileId,
    required this.onOpenQuestion,
    super.key,
  });

  @override
  ConsumerState<OwnAnswersScreen> createState() => _OwnAnswersScreenState();
}

class _OwnAnswersScreenState extends ConsumerState<OwnAnswersScreen> {
  late final OwnAnswersCubit _cubit = OwnAnswersCubit(
    profileId: widget.profileId,
    questionsApi: ref.read(coreQuestionsApiProvider),
  );
  late final OpenAnswerCubit _opening = OpenAnswerCubit(
    profileId: widget.profileId,
    notebookApi: ref.read(coreNotebookApiProvider),
  );

  @override
  void initState() {
    super.initState();
    unawaited(_cubit.load());
  }

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).notebookAnswers;

    return BlocConsumer<OpenAnswerCubit, OpenAnswerState>(
      bloc: _opening,
      listener: (_, opening) => _openOrSayWhyNot(opening),
      builder: (_, opening) => Scaffold(
        appBar: AppBar(
          title: Text(texts.own.title),
          bottom: opening is OpenAnswerReading
              ? const PreferredSize(
                  preferredSize: Size.fromHeight(4),
                  child: LinearProgressIndicator(
                    key: OwnAnswersScreenKeys.opening,
                  ),
                )
              : null,
        ),
        body: BlocBuilder<OwnAnswersCubit, OwnAnswersState>(
          bloc: _cubit,
          builder: (_, state) => switch (state) {
            OwnAnswersLoading() => const NotebookSkeleton.page(
              key: OwnAnswersScreenKeys.loading,
              shape: NotebookSkeletonShape.cards,
            ),
            OwnAnswersLoadFailed(:final error) => ScrollWhenTooTall(
              child: CoreStatusView.retryableError(
                key: OwnAnswersScreenKeys.loadFailed,
                title: texts.own.loadFailed,
                message: error.userMessage,
                onRetry: () => unawaited(_cubit.retry()),
              ),
            ),
            final OwnAnswersLoaded loaded => OwnAnswersLoadedView(
              state: loaded,
              onRefresh: _cubit.load,
              onRetry: () => unawaited(_cubit.retry()),
              onFilter: _cubit.filterBy,
              onSearch: _cubit.search,
              onOpenAnswer: (answer) =>
                  unawaited(_opening.readQuestionOf(answer)),
            ),
          },
        ),
      ),
    );
  }

  void _openOrSayWhyNot(OpenAnswerState opening) {
    switch (opening) {
      case OpenAnswerReady(:final question):
        unawaited(_openThenReload(question));
      case OpenAnswerFailed(:final error):
        _say(OwnAnswersScreenKeys.openFailed, error.userMessage);
      case OpenAnswerGone():
        _say(
          OwnAnswersScreenKeys.questionGone,
          Translations.of(context).notebookAnswers.own.questionLeftRule,
        );
      case OpenAnswerIdle() || OpenAnswerReading():
        break;
    }
  }

  void _say(Key key, String words) => ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text(words, key: key)));

  Future<void> _openThenReload(QuestionToAnswer question) async {
    // Read after he pressed back, the day opens nothing.
    final isHere = context.isCurrentRoute;
    try {
      if (isHere) await widget.onOpenQuestion(question);
    } finally {
      if (!_opening.isClosed) _opening.forgetQuestion();
    }
    if (mounted && isHere) await _cubit.reload();
  }

  @override
  void dispose() {
    unawaited(_cubit.close());
    unawaited(_opening.close());

    super.dispose();
  }
}

abstract final class OwnAnswersScreenKeys extends WidgetKeys {
  static const Key loading = ValueKey((OwnAnswersScreenKeys, #loading));
  static const Key loadFailed = ValueKey((OwnAnswersScreenKeys, #loadFailed));
  static const Key opening = ValueKey((OwnAnswersScreenKeys, #opening));
  static const Key openFailed = ValueKey((OwnAnswersScreenKeys, #openFailed));
  static const Key questionGone = ValueKey(
    (OwnAnswersScreenKeys, #questionGone),
  );
}
