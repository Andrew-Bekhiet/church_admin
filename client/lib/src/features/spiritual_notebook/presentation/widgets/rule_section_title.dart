import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:material_ui/material_ui.dart';

class RuleSectionTitle extends StatelessWidget {
  final String title;
  final Widget? trailing;

  const RuleSectionTitle({required this.title, this.trailing, super.key});

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: 8,
    children: [
      Text(
        title,
        key: RuleSectionTitleKeys.title,
        style: TextTheme.of(
          context,
        ).titleSmall?.copyWith(fontWeight: FontWeight.w700),
      ),
      ?trailing,
    ],
  );
}

abstract final class RuleSectionTitleKeys extends WidgetKeys {
  static const Key title = ValueKey((RuleSectionTitleKeys, #title));
}
