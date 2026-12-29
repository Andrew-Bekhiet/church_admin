import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/followed_answer.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/cairo_day_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/followed_answer_text.dart';
import 'package:material_ui/material_ui.dart';

class FollowedAnswerCard extends StatelessWidget {
  final FollowedAnswer answer;

  const FollowedAnswerCard({required this.answer, super.key});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 4,
    children: [
      Text(
        CairoDay.tryParseWire(answer.day)?.dayAndMonth ?? answer.day,
        key: FollowedAnswerCardKeys.day,
        style: TextTheme.of(context).bodySmall,
      ),
      Text(
        answer.questionText,
        key: FollowedAnswerCardKeys.question,
        style: TextTheme.of(context).titleSmall,
      ),
      FollowedAnswerText(answer: answer, questionShown: answer.questionText),
    ],
  );
}

abstract final class FollowedAnswerCardKeys extends WidgetKeys {
  static const Key day = ValueKey((FollowedAnswerCardKeys, #day));
  static const Key question = ValueKey((FollowedAnswerCardKeys, #question));
}
