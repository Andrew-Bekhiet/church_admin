import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/servant_water_drop.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/theme/spiritual_notebook_colors.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/streak_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_water_today.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// «نوتتي النهارده»: the servant's tree, his streak and today's water, with
/// the way into his notebook.
class HomeNotebookTodayCard extends StatelessWidget {
  static const double _treeSize = 84;

  /// The tree as Khen Etfi draws it; it shows in a small circle.
  final Widget tree;

  /// The tree's shape and thirst: «بذرة · مروية».
  final String treeStatus;

  /// Days in a row; none shows at zero.
  final int streak;

  /// Today's drops; the water shows only when the day has some.
  final List<ServantWaterDrop> water;
  final VoidCallback onOpen;
  final Widget? tag;

  const HomeNotebookTodayCard({
    required this.tree,
    required this.treeStatus,
    required this.streak,
    required this.water,
    required this.onOpen,
    this.tag,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).home;
    final colorScheme = ColorScheme.of(context);
    final textTheme = TextTheme.of(context);
    final doneCount = water.where((drop) => drop.done).length;

    return Card.outlined(
      key: HomeNotebookTodayCardKeys.self,
      color: colorScheme.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      child: MergeSemantics(
        child: InkWell(
          onTap: onOpen,
          child: Padding(
            padding: const EdgeInsetsDirectional.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 14,
              children: [
                Row(
                  spacing: 14,
                  children: [
                    ClipOval(
                      child: SizedBox.square(
                        key: HomeNotebookTodayCardKeys.tree,
                        dimension: _treeSize,
                        child: tree,
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 2,
                        children: [
                          Row(
                            spacing: 8,
                            children: [
                              Flexible(
                                child: Text(
                                  texts.notebookToday.title,
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (tag case final tag?)
                                KeyedSubtree(
                                  key: HomeNotebookTodayCardKeys.tag,
                                  child: tag,
                                ),
                            ],
                          ),
                          Text(
                            treeStatus,
                            key: HomeNotebookTodayCardKeys.treeStatus,
                            style: textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (streak > 0)
                            Row(
                              spacing: 6,
                              children: [
                                Icon(
                                  Symbols.local_fire_department,
                                  size: 16,
                                  fill: 1,
                                  color: SpiritualNotebookColors.of(
                                    context,
                                  ).warning,
                                ),
                                Flexible(
                                  child: Text(
                                    streak.streakInWords,
                                    key: HomeNotebookTodayCardKeys.streak,
                                    style: textTheme.bodyMedium?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (water.isNotEmpty)
                  Semantics(
                    label: texts.notebookToday.water(
                      done: doneCount.inArabicDigits,
                      total: water.length.inArabicDigits,
                    ),
                    child: ExcludeSemantics(
                      child: ServantWaterToday(
                        key: HomeNotebookTodayCardKeys.water,
                        drops: water,
                      ),
                    ),
                  ),
                ExcludeSemantics(
                  child: FilledButton(
                    key: HomeNotebookTodayCardKeys.openButton,
                    onPressed: onOpen,
                    child: Text(texts.notebookToday.open),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

abstract final class HomeNotebookTodayCardKeys extends WidgetKeys {
  static const Key self = ValueKey((HomeNotebookTodayCardKeys, #self));
  static const Key tree = ValueKey((HomeNotebookTodayCardKeys, #tree));
  static const Key tag = ValueKey((HomeNotebookTodayCardKeys, #tag));
  static const Key treeStatus = ValueKey(
    (HomeNotebookTodayCardKeys, #treeStatus),
  );
  static const Key streak = ValueKey((HomeNotebookTodayCardKeys, #streak));
  static const Key water = ValueKey((HomeNotebookTodayCardKeys, #water));
  static const Key openButton = ValueKey(
    (HomeNotebookTodayCardKeys, #openButton),
  );
}
