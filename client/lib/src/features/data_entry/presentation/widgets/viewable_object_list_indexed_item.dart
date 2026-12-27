import 'package:church_admin/src/features/data_entry/application/list_selection/list_selection_cubit.dart';
import 'package:church_admin/src/features/data_entry/domain/models/viewable.dart';
import 'package:church_admin/src/features/data_entry/domain/models/viewable_object_widget_config.dart';
import 'package:church_admin/src/features/data_entry/presentation/viewable_object_list_controller.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/viewable_object_list.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/viewable_object_list_item.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class ViewableObjectListIndexedItem<T extends Viewable>
    extends StatelessWidget {
  final int index;
  final List<T> items;
  final ViewableObjectList<T> list;

  const ViewableObjectListIndexedItem({
    required this.index,
    required this.items,
    required this.list,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    if (index >= items.length) {
      return StreamBuilder(
        stream: list.objectsController.onLoadingChanged,
        builder: (_, state) =>
            state.hasData &&
                state.requireData &&
                (list.type != ViewableObjectListType.list ||
                    index == items.length)
            ? const Center(child: CircularProgressIndicator())
            : const SizedBox(height: 120),
      );
    }

    return ViewableObjectListItem(
      key: ValueKey(items[index]),
      item: items[index],
      selection: context.read<ListSelectionCubit>(),
      itemBuilder: list.itemBuilder,
      viewableObjectWidgetConfig: list.viewableObjectWidgetConfig,
      addSeparator:
          list.addSeparator &&
          index < items.length - 1 &&
          list.type == ViewableObjectListType.list,
    );
  }
}
