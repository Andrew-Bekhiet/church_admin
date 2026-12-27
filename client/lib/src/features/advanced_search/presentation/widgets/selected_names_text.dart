import 'package:church_admin/src/core/domain/entity/viewable_with_id.dart';
import 'package:material_ui/material_ui.dart';

class SelectedNamesText<T extends ViewableWithID> extends StatelessWidget {
  final Set<T> selected;

  const SelectedNamesText({required this.selected, super.key});

  @override
  Widget build(BuildContext context) =>
      Text(selected.map((e) => e.name).join(', '));
}
