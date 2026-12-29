import 'dart:async';

import 'package:church_admin/src/features/spiritual_notebook/application/rule_questions_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/rule_questions_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/question_suggestion_chips.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The Core's suggestions, as they are read; a failed read is tried again.
class RuleSuggestions extends StatefulWidget {
  final RuleQuestionsCubit questions;
  final ValueChanged<String> onChosen;

  const RuleSuggestions({
    required this.questions,
    required this.onChosen,
    super.key,
  });

  @override
  State<RuleSuggestions> createState() => _RuleSuggestionsState();
}

class _RuleSuggestionsState extends State<RuleSuggestions> {
  @override
  void initState() {
    super.initState();
    unawaited(widget.questions.loadAgainIfFailed());
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<RuleQuestionsCubit, RuleQuestionsState>(
        bloc: widget.questions,
        builder: (_, state) => QuestionSuggestionChips(
          suggestions: state.suggestions,
          onChosen: widget.onChosen,
        ),
      );
}
