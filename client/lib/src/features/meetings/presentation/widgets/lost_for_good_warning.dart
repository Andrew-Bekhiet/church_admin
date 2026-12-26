import 'package:material_ui/material_ui.dart';

class LostForGoodWarning extends StatelessWidget {
  const LostForGoodWarning({super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      'لن تستطيع تشغيله من جديد بعد الحفظ',
      style: TextTheme.of(
        context,
      ).bodyMedium?.copyWith(color: ColorScheme.of(context).onSurfaceVariant),
    );
  }
}
