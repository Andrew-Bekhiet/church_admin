import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// One item of a rule as it reads: its name (a free item's title, a
/// reading's book), what its name leaves out, where it comes from when a
/// class's or service's rule put it there or raised its target, and its
/// daily target. An item of the program, with nothing under its name, lays
/// out as it did before group rules.
///
/// It sits on a [ServantRuleItemsCard], which the theme paints in
/// `primaryContainer`, so its lines take that card's on-colour.
class ServantRuleItemRow extends StatelessWidget {
  final RuleItem item;

  /// Where it comes from; none when the rule's header already says it.
  final String? source;

  /// Which rule raised its target («زوّده قانون فصل رابعة لـ ٩»); none when
  /// no rule did.
  final String? raised;

  const ServantRuleItemRow({
    required this.item,
    this.source,
    this.raised,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = TextTheme.of(context);
    final onCard = ColorScheme.of(context).onPrimaryContainer;
    final secondaryStyle = textTheme.bodySmall?.copyWith(color: onCard);
    final icon = item.reading == null
        ? NotebookItemCatalog.iconFor(item.key)
        : Symbols.menu_book;
    final target = switch (item) {
      RuleItem(isCheck: true) => 'علامة',
      RuleItem(reading: _?) => null,
      RuleItem(:final target) => 'الهدف: ${target.inArabicDigits}',
    };
    final lines = [
      if (item.detailInWords case final detail?)
        Text(detail, style: secondaryStyle),
      if (source case final source?)
        Text(
          source,
          key: ServantRuleItemRowKeys.sourceFor(item.key),
          style: secondaryStyle?.copyWith(fontWeight: FontWeight.w600),
        ),
      if (raised case final raised?)
        Text(
          raised,
          key: ServantRuleItemRowKeys.raisedFor(item.key),
          style: secondaryStyle?.copyWith(fontWeight: FontWeight.w600),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
    ];
    final linesUnderName = lines.isEmpty
        ? null
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: lines,
          );

    final name = Text(
      item.name,
      key: ServantRuleItemRowKeys.nameFor(item.key),
      style: textTheme.bodyMedium?.copyWith(color: onCard),
    );

    return Row(
      crossAxisAlignment: linesUnderName == null
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      spacing: 10,
      children: [
        Icon(icon, size: 20, color: onCard),
        Expanded(
          child: switch (linesUnderName) {
            final lines? => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [name, lines],
            ),
            null => name,
          },
        ),
        if (target != null)
          Text(
            target,
            style: textTheme.labelMedium?.copyWith(color: onCard),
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
  static Key raisedFor(String itemKey) =>
      ValueKey((ServantRuleItemRowKeys, #raisedFor, itemKey));
}
