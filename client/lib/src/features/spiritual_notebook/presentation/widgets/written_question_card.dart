import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_question.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/answer_visibility_in_words.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// A question written on the standing questions screen, not yet in the rule.
class WrittenQuestionCard extends StatelessWidget {
  final RuleQuestion question;

  /// Its place among the written ones.
  final int index;

  final VoidCallback onRemove;

  const WrittenQuestionCard({
    required this.question,
    required this.index,
    required this.onRemove,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);

    return Card.outlined(
      margin: EdgeInsets.zero,
      color: ColorScheme.of(context).surfaceContainerLowest,
      child: ListTile(
        title: Text(
          question.text,
          key: WrittenQuestionCardKeys.textFor(index),
        ),
        subtitle: Text(
          question.visibility.followerLabelIn(texts),
        ),
        trailing: IconButton(
          key: WrittenQuestionCardKeys.removeFor(index),
          tooltip: texts.notebookAnswers.question.remove,
          icon: const Icon(Symbols.close),
          onPressed: onRemove,
        ),
      ),
    );
  }
}

abstract final class WrittenQuestionCardKeys extends WidgetKeys {
  static Key textFor(int index) =>
      ValueKey((WrittenQuestionCardKeys, #textFor, index));

  static Key removeFor(int index) =>
      ValueKey((WrittenQuestionCardKeys, #removeFor, index));
}
