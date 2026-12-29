import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_entry.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/theme/spiritual_notebook_colors.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/rule_entry_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/rule_item_icon.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/rule_verses_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_tag.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_tile.dart';
import 'package:material_ui/material_ui.dart';

class RuleEntryTile extends StatelessWidget {
  static const int _nameLines = 2;
  static const int _tagLines = 3;

  final RuleEntry entry;
  final bool isReadOnly;
  final List<CoreCohort> knownCohorts;
  final VoidCallback? onTap;

  /// Whether the reader is the one whose rule it is.
  final bool isReadersOwn;

  final CairoDay? today;

  final CairoDay? endsOn;

  const RuleEntryTile({
    required this.entry,
    required this.isReadOnly,
    this.knownCohorts = const [],
    this.isReadersOwn = false,
    this.onTap,
    this.today,
    this.endsOn,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);

    final textTheme = TextTheme.of(context);
    final colorScheme = ColorScheme.of(context);
    final entry = this.entry;
    final item = entry.item;
    final muted = textTheme.labelSmall?.copyWith(
      color: colorScheme.onSurfaceVariant,
    );
    final accent = entry.isInRule
        ? SpiritualNotebookColors.of(context).accent
        : colorScheme.onSurfaceVariant;

    return RuleTile(
      key: RuleEntryTileKeys.tileFor(item.key),
      isInRule: entry.isInRule,
      isReadOnly: isReadOnly,
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          if (entry.numberIn(texts) case final number?)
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
              item.icon,
              size: 20,
              color: accent,
            ),
          Text(
            entry.tileCaptionIn(texts),
            key: RuleEntryTileKeys.nameFor(item.key),
            style: textTheme.labelMedium?.copyWith(
              color: colorScheme.onSurface,
            ),
            textAlign: TextAlign.center,
            maxLines: isReadOnly ? null : _nameLines,
            overflow: isReadOnly ? null : TextOverflow.ellipsis,
          ),
          if (entry.readingIn(texts) case final reading?)
            Text(
              reading,
              key: RuleEntryTileKeys.readingFor(item.key),
              style: muted,
              textAlign: TextAlign.center,
            ),
          if (item.verses?.detailFrom(
                today ?? CairoDay.today(),
                endsOn: endsOn,
              )
              case final verses?)
            Text(
              verses,
              key: RuleEntryTileKeys.versesFor(item.key),
              style: muted,
              textAlign: TextAlign.center,
            ),
          if (entry.daysIn(texts) case final days?)
            Text(
              days,
              key: RuleEntryTileKeys.daysFor(item.key),
              style: muted,
              textAlign: TextAlign.center,
            ),
          for (final (index, raise)
              in entry.raisesIn(texts, known: knownCohorts).indexed)
            Text(
              raise,
              key: RuleEntryTileKeys.raisedFor(item.key, index),
              style: muted,
              textAlign: TextAlign.center,
            ),
          for (final (index, source)
              in entry
                  .sourcesIn(
                    texts,
                    known: knownCohorts,
                    toItsWriter: isReadersOwn,
                  )
                  .indexed)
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
  static Key versesFor(String itemKey) =>
      ValueKey((RuleEntryTileKeys, #versesFor, itemKey));
  static Key daysFor(String itemKey) =>
      ValueKey((RuleEntryTileKeys, #daysFor, itemKey));
  static Key raisedFor(String itemKey, [int index = 0]) =>
      ValueKey((RuleEntryTileKeys, #raisedFor, itemKey, index));
  static Key tagFor(String itemKey, [int index = 0]) =>
      ValueKey((RuleEntryTileKeys, #tagFor, itemKey, index));
}
