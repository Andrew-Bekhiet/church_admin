import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_verse.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/answer_question_screen.dart';
import 'package:material_ui/material_ui.dart';

class AnswerVerseChip extends StatelessWidget {
  final AnswerVerse? verse;

  /// Neither picked nor removed without its callback.
  final VoidCallback? onPick;
  final VoidCallback? onRemove;

  const AnswerVerseChip({
    required this.verse,
    this.onPick,
    this.onRemove,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).notebookAnswers;

    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: InputChip(
        key: AnswerQuestionScreenKeys.verse,
        label: Text(
          verse?.inWords ?? texts.answer.pickVerse,
          key: AnswerVerseChipKeys.label,
        ),
        onPressed: onPick,
        onDeleted: verse == null ? null : onRemove,
        deleteButtonTooltipMessage: texts.answer.removeVerse,
      ),
    );
  }
}

abstract final class AnswerVerseChipKeys extends WidgetKeys {
  static const Key label = ValueKey((AnswerVerseChipKeys, #label));
}
