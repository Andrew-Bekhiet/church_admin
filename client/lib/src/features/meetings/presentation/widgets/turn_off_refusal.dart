import 'package:material_ui/material_ui.dart';

class TurnOffRefusal extends StatelessWidget {
  const TurnOffRefusal({super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      'لا يمكنك إيقافه لأنه يسجل من ليست لديك صلاحية تسجيلهم',
      style: TextTheme.of(
        context,
      ).bodyMedium?.copyWith(color: ColorScheme.of(context).onSurfaceVariant),
    );
  }
}
