import 'package:church_admin/church_admin.dart';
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
