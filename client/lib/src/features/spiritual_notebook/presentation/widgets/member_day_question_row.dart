import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_answer_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/followed_answer.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/day_item_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/followed_answer_text.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// A question of a member's day. It never draws the day's own copy of an
/// answer: only what a follower is given.
class MemberDayQuestionRow extends StatelessWidget {
  final DayItem item;
  final FollowedAnswer? answer;

  const MemberDayQuestionRow({required this.item, this.answer, super.key});

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);
    final questionShown = item.question?.text ?? item.nameIn(texts);
    final isAnswered = item.answerState is! Unanswered;
    final opens = answer?.text != null || answer?.verse != null;
    const icon = Icon(Symbols.psychology_alt);
    final name = Text(
      questionShown,
      key: MemberDayQuestionRowKeys.nameFor(item.key),
    );
    final answered = Text(
      isAnswered
          ? texts.notebookAnswers.person.answered
          : texts.notebookAnswers.person.notYet,
      key: MemberDayQuestionRowKeys.answeredFor(item.key),
    );
    final words = switch (answer) {
      final answer? => FollowedAnswerText(
        answer: answer,
        questionShown: questionShown,
        isUnderAnswered: isAnswered,
      ),
      null => null,
    };

    if (words != null && opens) {
      return ExpansionTile(
        key: MemberDayQuestionRowKeys.opensFor(item.key),
        leading: icon,
        title: name,
        subtitle: answered,
        shape: const Border(),
        childrenPadding: const EdgeInsetsDirectional.only(
          start: 16,
          end: 16,
          bottom: 12,
        ),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        expandedAlignment: AlignmentDirectional.centerStart,
        children: [words],
      );
    }

    return ListTile(
      leading: icon,
      title: name,
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [answered, ?words],
      ),
    );
  }
}

abstract final class MemberDayQuestionRowKeys extends WidgetKeys {
  static Key nameFor(String itemKey) =>
      ValueKey((MemberDayQuestionRowKeys, #nameFor, itemKey));
  static Key answeredFor(String itemKey) =>
      ValueKey((MemberDayQuestionRowKeys, #answeredFor, itemKey));
  static Key opensFor(String itemKey) =>
      ValueKey((MemberDayQuestionRowKeys, #opensFor, itemKey));
}
