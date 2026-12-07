import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class ServantTreeStatusCard extends StatelessWidget {
  final TreeSnapshot? tree;

  const ServantTreeStatusCard({this.tree, super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = TextTheme.of(context);
    final notebookColors = SpiritualNotebookColors.of(context);
    final thirstState = tree?.thirst.state ?? TreeThirstState.none;
    final shapeLabel = NotebookItemCatalog.treeShapeLabel(tree?.shape);
    final onContainer = notebookColors.onThirstContainerColor(thirstState);

    return Semantics(
      container: true,
      label:
          '$shapeLabel، الحالة: ${thirstState.arabicLabel}، المرحلة ${tree?.stage ?? 0}',
      child: Card.filled(
        color: notebookColors.thirstContainerColor(thirstState),
        child: Padding(
          padding: const EdgeInsetsDirectional.all(16),
          child: Row(
            spacing: 12,
            children: [
              ExcludeSemantics(
                child: CircleAvatar(
                  radius: 26,
                  backgroundColor: notebookColors.thirstColor(thirstState),
                  foregroundColor: notebookColors.onThirstColor(thirstState),
                  child: const Icon(Symbols.park, size: 28),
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
                      'الحالة: ${thirstState.arabicLabel} · المرحلة ${tree?.stage ?? 0}',
                      style: textTheme.bodySmall?.copyWith(color: onContainer),
                    ),
                    if (tree case TreeSnapshot(
                      dead: false,
                      thirst: TreeThirst(:final diesAt?),
                    ))
                      Text(
                        'اسقيها قبل يوم ${CairoDay.of(diesAt).wire} عشان متدبلش',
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
  static const Key diesOn = ValueKey((ServantTreeStatusCardKeys, #diesOn));
}
