import 'package:church_admin/src/features/data_entry/domain/models/viewable.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/viewable_object_widget.dart';
import 'package:material_ui/material_ui.dart';

class ObjectSelectionPreview<T extends Viewable> extends StatelessWidget {
  final T value;

  const ObjectSelectionPreview(this.value, {super.key});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ViewableObjectWidget(value, isDense: true),
    );
  }
}
