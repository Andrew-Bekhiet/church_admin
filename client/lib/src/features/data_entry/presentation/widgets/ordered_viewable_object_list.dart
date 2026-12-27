import 'package:church_admin/src/features/data_entry/domain/models/viewable.dart';
import 'package:church_admin/src/features/data_entry/domain/models/viewable_object_widget_config.dart';
import 'package:church_admin/src/features/data_entry/presentation/list_arrangement_controller.dart';
import 'package:church_admin/src/features/data_entry/presentation/viewable_object_list_controller.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/viewable_object_list.dart';
import 'package:material_ui/material_ui.dart';

class OrderedViewableObjectList<T extends Viewable> extends StatelessWidget {
  final ListArrangementController arrangementController;
  final ViewableObjectListController<T> objectsController;

  const OrderedViewableObjectList({
    required this.arrangementController,
    required this.objectsController,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: arrangementController.stream,
      initialData: arrangementController.value,
      builder: (context, arrangementSnapshot) => ViewableObjectList(
        scrollController: PrimaryScrollController.maybeOf(context),
        nestedScrollOverlapHandle:
            NestedScrollView.sliverOverlapAbsorberHandleFor(context),
        viewableObjectWidgetConfig: ViewableObjectWidgetConfig(
          secondLineField: arrangementSnapshot.data?.effectiveSecondLineField,
        ),
        objectsController: objectsController,
      ),
    );
  }
}
