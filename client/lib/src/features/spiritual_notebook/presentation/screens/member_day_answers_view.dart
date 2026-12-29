import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// A day's sheet that reads what he answered on it, once it is open.
class MemberDayAnswersView extends StatefulWidget {
  /// The marks alone where his answers are not asked for.
  static Future<void> show(
    BuildContext context, {
    required DayView day,
    required List<CoreCohort> knownCohorts,
    required PersonAnswersCubit answers,
  }) {
    final showsAnswers = answers.areAnswersAsked;

    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: showsAnswers,
      useSafeArea: true,
      builder: (context) => showsAnswers
          ? MemberDayAnswersView(
              day: day,
              knownCohorts: knownCohorts,
              answers: answers,
            )
          : MemberDaySheet(
              day: day,
              answers: null,
              knownCohorts: knownCohorts,
            ),
    );
  }

  final DayView day;
  final List<CoreCohort> knownCohorts;
  final PersonAnswersCubit answers;

  const MemberDayAnswersView({
    required this.day,
    required this.knownCohorts,
    required this.answers,
    super.key,
  });

  @override
  State<MemberDayAnswersView> createState() => _MemberDayAnswersViewState();
}

class _MemberDayAnswersViewState extends State<MemberDayAnswersView> {
  @override
  void initState() {
    super.initState();
    unawaited(_read());
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<PersonAnswersCubit, PersonAnswersState>(
        bloc: widget.answers,
        builder: (context, state) => MemberDaySheet(
          day: widget.day,
          knownCohorts: widget.knownCohorts,
          answers: state.answersFor(widget.day),
          onRetry: () => unawaited(_read()),
        ),
      );

  Future<void> _read() =>
      widget.answers.readAnswersOf(widget.day, isWanted: () => mounted);
}
