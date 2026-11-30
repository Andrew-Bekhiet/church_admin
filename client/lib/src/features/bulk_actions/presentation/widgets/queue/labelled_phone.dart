import 'package:material_ui/material_ui.dart';

class LabelledPhone extends StatelessWidget {
  final String? label;
  final String phone;
  final Key? phoneKey;
  final Color? phoneColor;

  const LabelledPhone({
    required this.label,
    required this.phone,
    this.phoneKey,
    this.phoneColor,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = TextTheme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label case final label?)
          Text(
            label,
            style: textTheme.bodySmall?.copyWith(
              color: ColorScheme.of(context).onSurfaceVariant,
            ),
          ),
        Text(
          phone,
          key: phoneKey,
          textDirection: TextDirection.ltr,
          style: textTheme.titleMedium?.copyWith(color: phoneColor),
        ),
      ],
    );
  }
}
