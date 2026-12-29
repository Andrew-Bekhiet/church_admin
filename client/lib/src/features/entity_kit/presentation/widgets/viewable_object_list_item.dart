import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/domain/entity/viewable.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/features/entity_kit/application/list_selection/list_selection_cubit.dart';
import 'package:church_admin/src/features/entity_kit/application/list_selection/list_selection_state.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/viewable_object_widget_config.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/viewable_object_list.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/viewable_object_widget.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class ViewableObjectListItem<T extends Viewable>
    extends ConsumerStatefulWidget {
  final T item;
  final ListSelectionCubit selection;
  final ItemBuilder<T>? itemBuilder;
  final ViewableObjectWidgetConfig<T>? viewableObjectWidgetConfig;
  final bool addSeparator;

  const ViewableObjectListItem({
    required this.item,
    required this.selection,
    this.addSeparator = true,
    this.itemBuilder,
    this.viewableObjectWidgetConfig,
    super.key,
  });

  @override
  ConsumerState<ViewableObjectListItem<T>> createState() =>
      _ViewableObjectListItemState<T>();
}

class _ViewableObjectListItemState<T extends Viewable>
    extends ConsumerState<ViewableObjectListItem<T>> {
  @override
  Widget build(BuildContext context) {
    return BlocSelector<ListSelectionCubit, ListSelectionState, bool?>(
      bloc: widget.selection,
      selector: (state) => state.maybeIsSelected(widget.item),
      builder: (context, isSelected) {
        final config =
            (widget.viewableObjectWidgetConfig ??
                    ViewableObjectWidgetConfig<T>())
                .copyWith(
                  onTap: _onTap,
                  onLongPress: _onLongPress,
                  selected: isSelected,
                  trailing: isSelected != null
                      ? Checkbox(
                          visualDensity: VisualDensity.compact,
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                          value: isSelected,
                          onChanged: (_) =>
                              widget.selection.toggle(widget.item),
                        )
                      : null,
                );

        final Widget itemWidget = switch (widget.itemBuilder) {
          final buildItem? => buildItem(context, widget.item, config),
          null => ViewableObjectWidget<T>(widget.item, config: config),
        };

        if (!widget.addSeparator) return itemWidget;

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            itemWidget,
            const Divider(),
          ],
        );
      },
    );
  }

  void _onTap(T item) {
    if (widget.selection.state is ListSelectionActive) {
      widget.selection.toggle(item);
    } else {
      final effectiveOnTap =
          widget.viewableObjectWidgetConfig?.onTap ??
          ViewableObjectWidgetConfig<T>().onTap ??
          ref.read(viewableObjectServiceProvider).onTap;

      effectiveOnTap(item);
    }
  }

  void _onLongPress(T item) {
    final effectiveOnLongPress =
        widget.viewableObjectWidgetConfig?.onLongPress ??
        ViewableObjectWidgetConfig<T>().onLongPress;

    if (effectiveOnLongPress != null) {
      effectiveOnLongPress(item);
    } else {
      switch (widget.selection.state) {
        case ListSelectionInactive():
          AnalyticsService.I.track(ListMultiSelectOpen(item));
          widget.selection.startSelectingWith(item);
        case ListSelectionActive():
          widget.selection.endUnlessAlwaysActive();
      }
    }
  }
}
