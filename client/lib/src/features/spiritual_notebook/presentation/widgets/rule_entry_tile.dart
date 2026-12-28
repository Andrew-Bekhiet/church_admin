import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class RuleEntryTile extends StatelessWidget {
  static const int _nameLines = 2;
  static const int _tagLines = 3;

  final RuleEntry entry;
  final bool isRead;
  final List<CoreCohort> knownCohorts;
  final VoidCallback? onTap;

  const RuleEntryTile({
    required this.entry,
    required this.isRead,
    this.knownCohorts = const [],
    this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = TextTheme.of(context);
    final colorScheme = ColorScheme.of(context);
    final entry = this.entry;
    final item = entry.item;
    final held = switch (entry) {
      HeldRuleEntry() => entry,
      OfferedRuleEntry() => null,
    };
    final muted = textTheme.labelSmall?.copyWith(
      color: colorScheme.onSurfaceVariant,
    );
    final accent = held == null
        ? colorScheme.onSurfaceVariant
        : SpiritualNotebookColors.of(context).warning;

    return RuleTile(
      key: RuleEntryTileKeys.tileFor(item.key),
      isInRule: held != null,
      isRead: isRead,
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          if (held?.numberInWords case final number?)
            Text(
              number,
              key: RuleEntryTileKeys.numberFor(item.key),
              style: textTheme.headlineSmall?.copyWith(
                color: accent,
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            )
          else
            Icon(
              item.reading == null
                  ? NotebookItemCatalog.iconFor(item.key)
                  : Symbols.menu_book,
              size: 20,
              color: accent,
            ),
          Text(
            entry.tileName,
            key: RuleEntryTileKeys.nameFor(item.key),
            style: textTheme.labelMedium?.copyWith(
              color: colorScheme.onSurface,
            ),
            textAlign: TextAlign.center,
            maxLines: isRead ? null : _nameLines,
            overflow: isRead ? null : TextOverflow.ellipsis,
          ),
          if (entry.readingInWords case final reading?)
            Text(
              reading,
              key: RuleEntryTileKeys.readingFor(item.key),
              style: muted,
              textAlign: TextAlign.center,
            ),
          if (held?.daysInWords case final days?)
            Text(
              days,
              key: RuleEntryTileKeys.daysFor(item.key),
              style: muted,
              textAlign: TextAlign.center,
            ),
          for (final (index, raise) in [
            ...?held?.raisesInWords(known: knownCohorts),
          ].indexed)
            Text(
              raise,
              key: RuleEntryTileKeys.raisedFor(item.key, index),
              style: muted,
              textAlign: TextAlign.center,
            ),
          for (final (index, source) in [
            ...?held?.sources(known: knownCohorts),
          ].indexed)
            RuleTag(
              key: RuleEntryTileKeys.tagFor(item.key, index),
              label: source.label,
              maxLines: source.namesDays ? null : _tagLines,
            ),
        ],
      ),
    );
  }
}

abstract final class RuleEntryTileKeys extends WidgetKeys {
  static Key tileFor(String itemKey) =>
      ValueKey((RuleEntryTileKeys, #tileFor, itemKey));
  static Key numberFor(String itemKey) =>
      ValueKey((RuleEntryTileKeys, #numberFor, itemKey));
  static Key nameFor(String itemKey) =>
      ValueKey((RuleEntryTileKeys, #nameFor, itemKey));
  static Key readingFor(String itemKey) =>
      ValueKey((RuleEntryTileKeys, #readingFor, itemKey));
  static Key daysFor(String itemKey) =>
      ValueKey((RuleEntryTileKeys, #daysFor, itemKey));
  static Key raisedFor(String itemKey, [int index = 0]) =>
      ValueKey((RuleEntryTileKeys, #raisedFor, itemKey, index));
  static Key tagFor(String itemKey, [int index = 0]) =>
      ValueKey((RuleEntryTileKeys, #tagFor, itemKey, index));
}
