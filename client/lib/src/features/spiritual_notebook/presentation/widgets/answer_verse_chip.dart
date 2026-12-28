import 'package:church_admin/church_admin.dart';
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
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: InputChip(
      key: AnswerQuestionScreenKeys.verse,
      label: Text(
        verse?.inWords ?? 'اختار آية',
        key: AnswerVerseChipKeys.label,
      ),
      onPressed: onPick,
      onDeleted: verse == null ? null : onRemove,
      deleteButtonTooltipMessage: 'شيل الآية',
    ),
  );
}

abstract final class AnswerVerseChipKeys extends WidgetKeys {
  static const Key label = ValueKey((AnswerVerseChipKeys, #label));
}
