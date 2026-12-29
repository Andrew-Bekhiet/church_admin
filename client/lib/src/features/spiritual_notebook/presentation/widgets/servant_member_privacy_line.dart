import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class ServantMemberPrivacyLine extends StatelessWidget {
  final bool showsAnswers;

  const ServantMemberPrivacyLine({required this.showsAnswers, super.key});

  @override
  Widget build(BuildContext context) {
    final color = ColorScheme.of(context).onSurfaceVariant;

    return Row(
      spacing: 8,
      children: [
        Icon(Symbols.lock, size: 16, color: color),
        Expanded(
          child: Text(
            showsAnswers
                ? 'مش بتشوف خزنته ولا مراجعة نفسه، ولا إجاباته الخاصة.'
                : 'مش بتشوف كتابته ولا خزنته ولا مراجعة نفسه.',
            key: ServantMemberPrivacyLineKeys.words,
            style: TextTheme.of(context).bodySmall?.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}

abstract final class ServantMemberPrivacyLineKeys extends WidgetKeys {
  static const Key words = ValueKey((ServantMemberPrivacyLineKeys, #words));
}
