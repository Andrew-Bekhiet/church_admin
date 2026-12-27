import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/viewable_object_list.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class HomeListHeader extends StatelessWidget {
  static ViewableObjectListType segmentOf(ViewableObjectListType listType) {
    return switch (listType) {
      ViewableObjectListType.list => ViewableObjectListType.list,
      ViewableObjectListType.grid ||
      ViewableObjectListType.grid3 => ViewableObjectListType.grid,
    };
  }

  final int? total;
  final String label;
  final ViewableObjectListType? listType;
  final VoidCallback? onToggleListType;

  const HomeListHeader({
    required this.total,
    required this.label,
    required this.listType,
    required this.onToggleListType,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final listType = this.listType;

    if (total == null && listType == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 16,
        vertical: 4,
      ),
      child: Row(
        children: [
          if (total case final total?)
            Expanded(
              child: Text(
                '$total $label',
                key: HomeListHeaderKeys.title,
                style: TextTheme.of(context).titleSmall,
              ),
            )
          else
            const Spacer(),
          if (listType != null)
            SegmentedButton<ViewableObjectListType>(
              showSelectedIcon: false,
              style: SegmentedButton.styleFrom(
                visualDensity: VisualDensity.compact,
              ),
              segments: const [
                ButtonSegment(
                  value: ViewableObjectListType.list,
                  icon: Icon(
                    Symbols.view_list,
                    key: HomeListHeaderKeys.listIcon,
                  ),
                  tooltip: 'قائمة',
                ),
                ButtonSegment(
                  value: ViewableObjectListType.grid,
                  icon: Icon(
                    Symbols.grid_view,
                    key: HomeListHeaderKeys.gridIcon,
                  ),
                  tooltip: 'شبكة',
                ),
              ],
              selected: {segmentOf(listType)},
              onSelectionChanged: onToggleListType == null
                  ? null
                  : (_) => onToggleListType?.call(),
            ),
        ],
      ),
    );
  }
}

abstract final class HomeListHeaderKeys extends WidgetKeys {
  static const Key title = ValueKey((HomeListHeaderKeys, #title));
  static const Key listIcon = ValueKey((HomeListHeaderKeys, #listIcon));
  static const Key gridIcon = ValueKey((HomeListHeaderKeys, #gridIcon));
}
