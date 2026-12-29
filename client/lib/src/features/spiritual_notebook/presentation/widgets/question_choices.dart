import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/question_error.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/notebook_choice_chip.dart';
import 'package:material_ui/material_ui.dart';

class QuestionChoices<T> extends StatelessWidget {
  final String title;
  final AdvancedFieldController<T, QuestionError> field;
  final List<(Key, String, T)> choices;

  const QuestionChoices({
    required this.title,
    required this.field,
    required this.choices,
    super.key,
  });

  @override
  Widget build(BuildContext context) => AdvancedFieldBuilder<T, QuestionError>(
    field: field,
    builder: (context, state, _) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Text(title, style: TextTheme.of(context).titleSmall),
        Wrap(
          spacing: 6,
          children: [
            for (final (key, label, value) in choices)
              NotebookChoiceChip(
                key: key,
                label: label,
                isSelected: state.value == value,
                onSelected: (_) => field.setValue(value),
              ),
          ],
        ),
      ],
    ),
  );
}
