import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

/// A rule's seven weekdays, for a servant who may not change it.
class ServantRuleReadOnlyView extends StatelessWidget {
  final RuleView rule;

  const ServantRuleReadOnlyView({required this.rule, super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = TextTheme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final weekday in rule.weekdays) ...[
          Padding(
            padding: const EdgeInsetsDirectional.only(top: 8, bottom: 4),
            child: Text(
              NotebookItemCatalog.weekdayLabel(weekday.weekday),
              style: textTheme.titleSmall,
            ),
          ),
          Card.outlined(
            key: ServantRuleReadOnlyViewKeys.weekdayFor(weekday.weekday),
            color: ColorScheme.of(context).surfaceContainerLowest,
            child: Column(
              children: [
                for (final (index, item) in weekday.items.indexed) ...[
                  if (index > 0) const Divider(height: 1),
                  ListTile(
                    leading: Icon(NotebookItemCatalog.iconFor(item.key)),
                    title: Text(NotebookItemCatalog.labelFor(item.key)),
                    trailing: Text(
                      item.isCheck
                          ? 'علامة'
                          : 'الهدف: ${item.target.inArabicDigits}',
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

abstract final class ServantRuleReadOnlyViewKeys extends WidgetKeys {
  static Key weekdayFor(int weekday) =>
      ValueKey((ServantRuleReadOnlyViewKeys, #weekdayFor, weekday));
}
