import 'package:church_admin/src/features/data_entry/domain/models/viewable.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/viewable_object_widget.dart';
import 'package:material_ui/material_ui.dart';

class ObjectSelectionPreviewList<T extends Viewable> extends StatelessWidget {
  final Set<T> values;

  const ObjectSelectionPreviewList(this.values, {super.key});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Column(
        children: [
          for (final value in values)
            ViewableObjectWidget(value, isDense: true),
        ],
      ),
    );
  }
}
