import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/viewable_object_list_type.dart';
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
    final texts = Translations.of(context).home;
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
                '${total.inArabicDigits} $label',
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
              segments: [
                ButtonSegment(
                  value: ViewableObjectListType.list,
                  icon: const Icon(
                    Symbols.view_list,
                    key: HomeListHeaderKeys.listIcon,
                  ),
                  tooltip: texts.listHeader.list,
                ),
                ButtonSegment(
                  value: ViewableObjectListType.grid,
                  icon: const Icon(
                    Symbols.grid_view,
                    key: HomeListHeaderKeys.gridIcon,
                  ),
                  tooltip: texts.listHeader.grid,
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
