import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// One item of a rule as it reads: its name (a free item's title, a
/// reading's book), what its name leaves out, where it comes from when a
/// class's or service's rule put it there, and its daily target.
class ServantRuleItemRow extends StatelessWidget {
  final RuleItem item;

  /// Where it comes from; none when the rule's header already says it.
  final String? source;

  const ServantRuleItemRow({required this.item, this.source, super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = TextTheme.of(context);
    // The secondary colour of the card: on the theme's tan card «primary»
    // does not read.
    final mutedColor = ColorScheme.of(context).onSurfaceVariant;
    final secondaryStyle = textTheme.bodySmall?.copyWith(color: mutedColor);
    final target = switch (item) {
      RuleItem(isCheck: true) => 'علامة',
      RuleItem(reading: _?) => null,
      RuleItem(:final target) => 'الهدف: ${target.inArabicDigits}',
    };

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10,
      children: [
        Icon(
          item.reading == null
              ? NotebookItemCatalog.iconFor(item.key)
              : Symbols.menu_book,
          size: 20,
          color: mutedColor,
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text(
                item.name,
                key: ServantRuleItemRowKeys.nameFor(item.key),
                style: textTheme.bodyMedium,
              ),
              if (item.detailInWords case final detail?)
                Text(detail, style: secondaryStyle),
              if (source case final source?)
                Text(
                  source,
                  key: ServantRuleItemRowKeys.sourceFor(item.key),
                  style: secondaryStyle?.copyWith(fontWeight: FontWeight.w600),
                ),
            ],
          ),
        ),
        if (target != null)
          Text(
            target,
            style: textTheme.labelMedium?.copyWith(color: mutedColor),
          ),
      ],
    );
  }
}

abstract final class ServantRuleItemRowKeys extends WidgetKeys {
  static Key nameFor(String itemKey) =>
      ValueKey((ServantRuleItemRowKeys, #nameFor, itemKey));
  static Key sourceFor(String itemKey) =>
      ValueKey((ServantRuleItemRowKeys, #sourceFor, itemKey));
}
