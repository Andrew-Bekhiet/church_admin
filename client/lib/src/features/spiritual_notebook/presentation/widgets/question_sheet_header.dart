import 'package:church_admin/src/core/utils/current_route.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/question_sheet.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class QuestionSheetHeader extends StatelessWidget {
  final bool isNew;

  const QuestionSheetHeader({required this.isNew, super.key});

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          isNew ? 'سؤال تأمل' : 'تعديل السؤال',
          style: TextTheme.of(context).titleLarge,
        ),
      ),
      IconButton(
        key: QuestionSheetKeys.close,
        tooltip: 'إغلاق',
        icon: const Icon(Symbols.close),
        onPressed: () {
          // Through the guard, as the back button goes.
          if (context.isCurrentRoute) Navigator.maybePop(context);
        },
      ),
    ],
  );
}
