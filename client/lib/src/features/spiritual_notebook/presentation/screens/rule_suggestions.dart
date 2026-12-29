import 'dart:async';

import 'package:church_admin/church_admin.dart';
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
        builder: (context, state) => QuestionSuggestionChips(
          suggestions: state.suggestions,
          onChosen: widget.onChosen,
        ),
      );
}
