import 'package:church_admin/src/core/domain/entity/viewable_with_id.dart';
import 'package:material_ui/material_ui.dart';

class SelectedNamesText<T extends ViewableWithID> extends StatelessWidget {
  final Set<T> selected;

  const SelectedNamesText({required this.selected, super.key});

  @override
  Widget build(BuildContext context) =>
      Text(selected.map(_nameToldApart).join(', '));

  String _nameToldApart(T object) => switch (object.distinguishingDetail) {
    final detail? => '${object.name} ($detail)',
    null => object.name,
  };
}
