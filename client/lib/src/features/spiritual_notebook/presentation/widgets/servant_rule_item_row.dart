import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// One item of a rule as it reads: its name (a free item's title, a
/// reading's book), what its name leaves out, where it comes from when a
/// class's or service's rule put it there or raised its target, and its
/// daily target. An item
/// of the program, with nothing under its name, lays out as it did before
/// group rules.
class ServantRuleItemRow extends StatelessWidget {
  final RuleItem item;

  /// Where it comes from; none when the rule's header already says it.
  final String? source;

  /// Which rule raised its target («زوّده قانون فصل رابعة لـ ٩»); none when
  /// no rule did.
  final String? raised;

  /// Whether it is a list tile, as in a rule's read-only weekdays, rather
  /// than a row in a weekday's card.
  final bool _isListTile;

  const ServantRuleItemRow({
    required this.item,
    this.source,
    this.raised,
    super.key,
  }) : _isListTile = false;

  /// The item as a list tile.
  const ServantRuleItemRow.listTile({
    required this.item,
    this.source,
    this.raised,
    super.key,
  }) : _isListTile = true;

  @override
  Widget build(BuildContext context) {
    final textTheme = TextTheme.of(context);
    // The secondary colour of the card: on the theme's tan card «primary»
    // does not read.
    final mutedColor = ColorScheme.of(context).onSurfaceVariant;
    final secondaryStyle = textTheme.bodySmall?.copyWith(color: mutedColor);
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

    if (_isListTile) {
      return ListTile(
        leading: Icon(icon),
        title: Text(item.name, key: ServantRuleItemRowKeys.nameFor(item.key)),
        subtitle: linesUnderName,
        trailing: target == null ? null : Text(target),
      );
    }
    final name = Text(
      item.name,
      key: ServantRuleItemRowKeys.nameFor(item.key),
      style: textTheme.bodyMedium,
    );

    return Row(
      crossAxisAlignment: linesUnderName == null
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      spacing: 10,
      children: [
        Icon(icon, size: 20, color: mutedColor),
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
  static Key raisedFor(String itemKey) =>
      ValueKey((ServantRuleItemRowKeys, #raisedFor, itemKey));
}
