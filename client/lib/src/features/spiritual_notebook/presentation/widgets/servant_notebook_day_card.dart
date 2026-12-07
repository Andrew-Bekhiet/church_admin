import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/symbols.dart';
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
              ListTile(
                key: ServantNotebookScreenKeys.itemTileFor(item.key),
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
                      onPressed: dayView.editable && item.value > 0
                          ? () => onMarkItem(item.key, item.value - 1)
                          : null,
                    ),
                    Text('${item.value}'),
                    IconButton(
                      key: ServantNotebookDayCardKeys.incrementFor(item.key),
                      tooltip: 'زيادة',
                      icon: const Icon(Symbols.add),
                      onPressed: dayView.editable && item.value < item.target
                          ? () => onMarkItem(item.key, item.value + 1)
                          : null,
                    ),
                  ],
                ),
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
