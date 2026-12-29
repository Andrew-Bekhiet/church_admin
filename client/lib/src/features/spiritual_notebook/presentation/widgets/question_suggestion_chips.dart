import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/question_sheet.dart';
import 'package:material_ui/material_ui.dart';

class QuestionSuggestionChips extends StatelessWidget {
  final List<String> suggestions;
  final ValueChanged<String> onChosen;

  const QuestionSuggestionChips({
    required this.suggestions,
    required this.onChosen,
    super.key,
  });

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 6,
    runSpacing: 6,
    children: [
      for (final (index, suggestion) in suggestions.indexed)
        ActionChip(
          key: QuestionSheetKeys.suggestionFor(index),
          label: Text(suggestion),
          onPressed: () => onChosen(suggestion),
        ),
    ],
  );
}
