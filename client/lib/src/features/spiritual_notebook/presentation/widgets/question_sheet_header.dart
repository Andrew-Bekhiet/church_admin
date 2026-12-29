import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/current_route.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/question_sheet.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class QuestionSheetHeader extends StatelessWidget {
  final bool isNew;

  const QuestionSheetHeader({required this.isNew, super.key});

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);

    return Row(
      children: [
        Expanded(
          child: Text(
            isNew
                ? texts.notebookAnswers.question.newTitle
                : texts.notebookAnswers.question.editTitle,
            style: TextTheme.of(context).titleLarge,
          ),
        ),
        IconButton(
          key: QuestionSheetKeys.close,
          tooltip: texts.notebook.actions.close,
          icon: const Icon(Symbols.close),
          onPressed: () {
            // Through the guard, as the back button goes.
            if (context.isCurrentRoute) Navigator.maybePop(context);
          },
        ),
      ],
    );
  }
}
