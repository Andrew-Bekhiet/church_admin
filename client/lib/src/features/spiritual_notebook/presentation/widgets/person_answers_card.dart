import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

/// The last answers of a member on his page. Takes no room until there is
/// something to say, as only the Core knows whether he has questions.
class PersonAnswersCard extends StatelessWidget {
  final PersonAnswersState state;
  final VoidCallback onRetry;
  final VoidCallback onOpenAll;

  const PersonAnswersCard({
    required this.state,
    required this.onRetry,
    required this.onOpenAll,
    super.key,
  });

  @override
  Widget build(BuildContext context) => switch (state) {
    final PersonAnswersLoadFailed failed => Card.outlined(
      key: PersonAnswersCardKeys.self,
      color: ColorScheme.of(context).surfaceContainerLowest,
      child: Padding(
        padding: const EdgeInsetsDirectional.all(14),
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          children: [
            const Text('تعذر تحميل إجاباته.', key: PersonAnswersCardKeys.note),
            if (failed.canRetry)
              TextButton(
                key: PersonAnswersCardKeys.retry,
                onPressed: failed is PersonAnswersRetrying ? null : onRetry,
                child: const Text('إعادة المحاولة'),
              ),
          ],
        ),
      ),
    ),
    final PersonAnswersLoaded loaded => Card.outlined(
      key: PersonAnswersCardKeys.self,
      color: ColorScheme.of(context).surfaceContainerLowest,
      child: Padding(
        padding: const EdgeInsetsDirectional.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            RuleSectionTitle(
              title: 'إجاباته',
              trailing: loaded.hasNoAnswers
                  ? null
                  : TextButton(
                      key: PersonAnswersCardKeys.all,
                      onPressed: onOpenAll,
                      child: const Text('كل إجاباته'),
                    ),
            ),
            if (loaded.lastWithWords.isEmpty)
              Text(
                loaded.hasNoAnswers
                    ? 'لسه مجاوبش على أسئلة.'
                    : 'مفيش كلام إجابات ظاهر ليك هنا.',
                key: PersonAnswersCardKeys.note,
              ),
            for (final answer in loaded.lastWithWords)
              FollowedAnswerCard(
                key: PersonAnswersCardKeys.answerFor(
                  answer.day,
                  answer.itemKey,
                ),
                answer: answer,
              ),
          ],
        ),
      ),
    ),
    PersonAnswersLoading() || PersonAnswersHidden() => const SizedBox.shrink(),
  };
}

abstract final class PersonAnswersCardKeys extends WidgetKeys {
  static const Key self = ValueKey((PersonAnswersCardKeys, #self));
  static const Key all = ValueKey((PersonAnswersCardKeys, #all));
  static const Key note = ValueKey((PersonAnswersCardKeys, #note));
  static const Key retry = ValueKey((PersonAnswersCardKeys, #retry));

  static Key answerFor(String day, String itemKey) =>
      ValueKey((PersonAnswersCardKeys, #answerFor, day, itemKey));
}
