import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/core/utils/left_to_right_text.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/notebook_item_catalog.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/program_tree_stage_def.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/tree_snapshot.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/tree_thirst.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/tree_thirst_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/theme/spiritual_notebook_colors.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/core_tree_mapping.dart';
import 'package:khen_efi_tree/khen_efi_tree.dart';
import 'package:material_ui/material_ui.dart';

class ServantTreeStatusCard extends StatelessWidget {
  static const double _treeSize = 72;

  final TreeSnapshot? tree;

  /// The program's tree stages, which name the shape of a tree the Core
  /// sends without one.
  final List<ProgramTreeStageDef> stages;

  const ServantTreeStatusCard({
    this.stages = const [],
    this.tree,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);
    final textTheme = TextTheme.of(context);
    final notebookColors = SpiritualNotebookColors.of(context);
    final thirstState = tree?.thirst.state ?? TreeThirstState.none;
    final shapeLabel = NotebookItemCatalog.treeShapeLabel(tree?.shape);
    final onContainer = notebookColors.onThirstContainerColor(thirstState);
    final drawn = switch (tree) {
      final tree? => CoreTreeMapping(stages: stages).inputOf(tree),
      null => const TreeInput(
        stage: TreeStage.seed,
        thirst: Thirst.watered,
        emptyGround: true,
      ),
    };

    return Semantics(
      container: true,
      label: texts.notebookDay.tree.statusSemantics(
        shape: shapeLabel,
        thirst: texts.notebook.treeThirst(thirst: thirstState),
        stage: (tree?.stage ?? 0).inArabicDigits,
      ),
      child: Card.filled(
        color: notebookColors.thirstContainerColor(thirstState),
        child: Padding(
          padding: const EdgeInsetsDirectional.all(16),
          child: Row(
            spacing: 12,
            children: [
              ExcludeSemantics(
                child: ClipOval(
                  child: SizedBox.square(
                    dimension: _treeSize,
                    child: LivingTree.fromInput(
                      key: ServantTreeStatusCardKeys.tree,
                      input: drawn,
                      frame: TreeFrame.card,
                      labels: false,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    Text(
                      shapeLabel,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: onContainer,
                      ),
                    ),
                    Text(
                      texts.notebookDay.tree.status(
                        thirst: texts.notebook.treeThirst(thirst: thirstState),
                        stage: (tree?.stage ?? 0).inArabicDigits,
                      ),
                      style: textTheme.bodySmall?.copyWith(color: onContainer),
                    ),
                    if (tree case TreeSnapshot(
                      dead: false,
                      thirst: TreeThirst(:final diesAt?),
                    ))
                      Text(
                        texts.notebookDay.tree.waterBefore(
                          date: CairoDay.of(diesAt).wire.leftToRightDate,
                        ),
                        key: ServantTreeStatusCardKeys.diesOn,
                        style: textTheme.bodySmall?.copyWith(
                          color: onContainer,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

abstract final class ServantTreeStatusCardKeys extends WidgetKeys {
  static const Key tree = ValueKey((ServantTreeStatusCardKeys, #tree));
  static const Key diesOn = ValueKey((ServantTreeStatusCardKeys, #diesOn));
}
