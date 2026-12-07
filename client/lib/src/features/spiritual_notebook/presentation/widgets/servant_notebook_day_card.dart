import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

class ServantNotebookDayCard extends StatelessWidget {
  final DayView dayView;
  final void Function(String itemKey, int value) onMarkItem;

  const ServantNotebookDayCard({
    required this.dayView,
    required this.onMarkItem,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Card.outlined(
      child: Column(
        children: [
          for (final (i, item) in dayView.items.indexed) ...[
            if (i > 0) const Divider(height: 1),
            if (item.isCheck)
              CheckboxListTile(
                key: ServantNotebookScreenKeys.itemTileFor(item.key),
                secondary: Icon(NotebookItemCatalog.iconFor(item.key)),
                title: Text(NotebookItemCatalog.labelFor(item.key)),
                value: item.isCompleted,
                onChanged: dayView.editable
                    ? (checked) => onMarkItem(item.key, checked == true ? 1 : 0)
                    : null,
              )
            else
              ServantCountItemTile(
                key: ServantNotebookScreenKeys.itemTileFor(item.key),
                item: item,
                editable: dayView.editable,
                onMarkItem: (value) => onMarkItem(item.key, value),
              ),
          ],
        ],
      ),
    );
  }
}

abstract final class ServantNotebookDayCardKeys extends WidgetKeys {
  static Key decrementFor(String itemKey) =>
      ValueKey((ServantNotebookDayCardKeys, #decrementFor, itemKey));

  static Key incrementFor(String itemKey) =>
      ValueKey((ServantNotebookDayCardKeys, #incrementFor, itemKey));
}
