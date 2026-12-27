import 'dart:async';

import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/tree_watering.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/notebook_item_catalog.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/progress_snapshot.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/theme/spiritual_notebook_colors.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/streak_in_words.dart';
import 'package:collection/collection.dart';
import 'package:khen_efi_tree/khen_efi_tree.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// The servant's tree on top of his notebook, with its stage, his streak,
/// what is left of the shown day's water and his level.
///
/// The tree drinks each time a new [watering] comes, unless the system asks
/// for reduced motion. A tap anywhere on it opens the progress.
class ServantNotebookHeader extends StatefulWidget {
  static const double _height = 226;
  static const double _radius = 24;
  static const double _overlayOpacity = 0.92;

  /// The tree as Khen Etfi draws it.
  final TreeInput tree;
  final ProgressSnapshot progress;

  /// The program's name for the current level (`levels.names`).
  final String levelName;

  /// What the notebook calls the shown day: «النهارده», «امبارح» …
  final String dayName;

  /// The drops of the shown day's water.
  final List<DayItem> water;
  final TreeWatering? watering;
  final ValueChanged<ProgressSnapshot>? onOpenProgress;

  const ServantNotebookHeader({
    required this.tree,
    required this.progress,
    required this.levelName,
    required this.dayName,
    required this.water,
    this.watering,
    this.onOpenProgress,
    super.key,
  });

  @override
  State<ServantNotebookHeader> createState() => _ServantNotebookHeaderState();
}

class _ServantNotebookHeaderState extends State<ServantNotebookHeader> {
  final TreeController _treeController = TreeController();

  @override
  void didUpdateWidget(ServantNotebookHeader oldWidget) {
    super.didUpdateWidget(oldWidget);
    final watering = widget.watering;
    if (watering == null || identical(watering, oldWidget.watering)) return;
    if (MediaQuery.disableAnimationsOf(context)) return;

    unawaited(_treeController.water());
  }

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);
    final colorScheme = ColorScheme.of(context);
    final textTheme = TextTheme.of(context);
    final notebookColors = SpiritualNotebookColors.of(context);
    final progress = widget.progress;
    final tree = progress.tree;
    final shapeLabel = NotebookItemCatalog.treeShapeLabel(tree.shape);
    final thirst = tree.thirst.state;
    final water = widget.water;
    final waterLeft = water.whereNot((item) => item.isCompleted).length;
    final (statusText, statusColor) = switch (water.length) {
      0 => (
        texts.notebook.treeThirst(thirst: thirst),
        notebookColors.thirstColor(thirst),
      ),
      _ when waterLeft <= 0 => (
        texts.notebookDay.header.watered(dayName: widget.dayName),
        notebookColors.success,
      ),
      _ => (
        texts.notebookDay.header.waterLeft(
          count: waterLeft.inArabicDigits,
          dayName: widget.dayName,
        ),
        thirst.needsAttention
            ? notebookColors.thirstColor(thirst)
            : colorScheme.primary,
      ),
    };
    final overlayColor = colorScheme.surface.withValues(
      alpha: ServantNotebookHeader._overlayOpacity,
    );
    final chipShape = ShapeDecoration(
      color: overlayColor,
      shape: const StadiumBorder(),
    );
    final openProgress = switch (widget.onOpenProgress) {
      final open? => () => open(progress),
      null => null,
    };

    return SizedBox(
      height: ServantNotebookHeader._height,
      child: GestureDetector(
        onTap: openProgress,
        excludeFromSemantics: true,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(ServantNotebookHeader._radius),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Semantics(
                image: openProgress == null,
                button: openProgress != null,
                label: texts.notebookDay.header.treeSemantics(
                  shape: shapeLabel,
                  thirst: texts.notebook.treeThirst(thirst: thirst),
                ),
                hint: openProgress == null
                    ? null
                    : Translations.of(context)
                          .notebookDay
                          .header
                          .openProgressHint,
                onTap: openProgress,
                child: LivingTree.fromInput(
                  key: ServantNotebookHeaderKeys.tree,
                  input: widget.tree,
                  frame: TreeFrame.card,
                  controller: _treeController,
                  labelStyle:
                      textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: notebookColors.success,
                      ) ??
                      LivingTree.defaultLabelStyle,
                ),
              ),
              PositionedDirectional(
                top: 12,
                start: 12,
                end: 12,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  spacing: 8,
                  children: [
                    Flexible(
                      child: DecoratedBox(
                        decoration: chipShape,
                        child: Padding(
                          padding: const EdgeInsetsDirectional.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          child: Text(
                            tree.stage > 0
                                ? texts.notebookDay.header.treeStage(
                                    shape: shapeLabel,
                                    stage: tree.stage.inArabicDigits,
                                  )
                                : shapeLabel,
                            key: ServantNotebookHeaderKeys.stage,
                            style: textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ),
                    if (progress.streak > 0)
                      DecoratedBox(
                        decoration: chipShape,
                        child: Padding(
                          padding: const EdgeInsetsDirectional.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            spacing: 4,
                            children: [
                              Icon(
                                Symbols.local_fire_department,
                                size: 16,
                                fill: 1,
                                color: notebookColors.warning,
                              ),
                              Text(
                                progress.streak.streakInWords,
                                key: ServantNotebookHeaderKeys.streak,
                                style: textTheme.labelLarge,
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              PositionedDirectional(
                bottom: 12,
                start: 12,
                end: 12,
                child: Material(
                  color: overlayColor,
                  borderRadius: BorderRadius.circular(14),
                  clipBehavior: Clip.antiAlias,
                  child: Semantics(
                    hint: openProgress == null
                        ? null
                        : Translations.of(context)
                              .notebookDay
                              .header
                              .openProgressHint,
                    child: InkWell(
                      key: ServantNotebookHeaderKeys.progressBar,
                      onTap: openProgress,
                      child: Padding(
                        padding: const EdgeInsetsDirectional.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        child: Row(
                          spacing: 8,
                          children: [
                            Expanded(
                              child: Text(
                                statusText,
                                key: ServantNotebookHeaderKeys.status,
                                style: textTheme.labelLarge?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: statusColor,
                                ),
                              ),
                            ),
                            Text(
                              texts.notebookDay.header.level(
                                levelName: widget.levelName,
                                part: progress.part.inArabicDigits,
                              ),
                              key: ServantNotebookHeaderKeys.level,
                              style: textTheme.labelLarge?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _treeController.dispose();

    super.dispose();
  }
}

abstract final class ServantNotebookHeaderKeys extends WidgetKeys {
  static const Key tree = ValueKey((ServantNotebookHeaderKeys, #tree));
  static const Key stage = ValueKey((ServantNotebookHeaderKeys, #stage));
  static const Key streak = ValueKey((ServantNotebookHeaderKeys, #streak));
  static const Key status = ValueKey((ServantNotebookHeaderKeys, #status));
  static const Key level = ValueKey((ServantNotebookHeaderKeys, #level));
  static const Key progressBar = ValueKey(
    (ServantNotebookHeaderKeys, #progressBar),
  );
}
