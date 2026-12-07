import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// An item counted up to its target, with minus and plus buttons.
class ServantCountItemTile extends StatelessWidget {
  final DayItem item;
  final bool editable;

  /// Sets the item's count.
  final ValueChanged<int> onMarkItem;

  const ServantCountItemTile({
    required this.item,
    required this.editable,
    required this.onMarkItem,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final canDecrement = editable && item.value > 0;
    final canIncrement = editable && item.value < item.target;

    return ListTile(
      leading: Icon(NotebookItemCatalog.iconFor(item.key)),
      title: Text(NotebookItemCatalog.labelFor(item.key)),
      subtitle: Text('${item.value} من ${item.target}'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            key: ServantNotebookDayCardKeys.decrementFor(item.key),
            tooltip: 'إنقاص',
            icon: const Icon(Symbols.remove),
            onPressed: canDecrement ? () => onMarkItem(item.value - 1) : null,
          ),
          Text('${item.value}'),
          IconButton(
            key: ServantNotebookDayCardKeys.incrementFor(item.key),
            tooltip: 'زيادة',
            icon: const Icon(Symbols.add),
            onPressed: canIncrement ? () => onMarkItem(item.value + 1) : null,
          ),
        ],
      ),
    );
  }
}
