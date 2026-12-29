import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/day_answers.dart';
import 'package:material_ui/material_ui.dart';

/// Says why a day's answers are not under its questions yet.
class MemberDayAnswersStatus extends StatelessWidget {
  final DayAnswers answers;
  final VoidCallback? onRetry;

  const MemberDayAnswersStatus({
    required this.answers,
    required this.onRetry,
    super.key,
  });

  @override
  Widget build(BuildContext context) => switch (answers) {
    DayAnswersSettled() => const SizedBox.shrink(),

    DayAnswersReading() => const Padding(
      padding: EdgeInsetsDirectional.all(8),
      child: Center(
        key: MemberDayAnswersStatusKeys.reading,
        child: CircularProgressIndicator(semanticsLabel: 'بنجيب إجاباته'),
      ),
    ),

    DayAnswersFailed(:final canRetry) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'تعذر تحميل إجاباته.',
          key: MemberDayAnswersStatusKeys.failed,
        ),
        if (canRetry)
          TextButton(
            key: MemberDayAnswersStatusKeys.retry,
            onPressed: onRetry,
            child: const Text('إعادة المحاولة'),
          ),
      ],
    ),

    DayAnswersOutOfReach() => const Text(
      'إجابات اليوم ده أقدم من اللي بيتجاب هنا، تلاقيها في «كل إجاباته».',
      key: MemberDayAnswersStatusKeys.outOfReach,
    ),
  };
}

abstract final class MemberDayAnswersStatusKeys extends WidgetKeys {
  static const Key reading = ValueKey((MemberDayAnswersStatusKeys, #reading));
  static const Key failed = ValueKey((MemberDayAnswersStatusKeys, #failed));
  static const Key retry = ValueKey((MemberDayAnswersStatusKeys, #retry));
  static const Key outOfReach = ValueKey(
    (MemberDayAnswersStatusKeys, #outOfReach),
  );
}
