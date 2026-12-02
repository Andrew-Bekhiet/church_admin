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
          for (int i = 0; i < dayView.items.length; i++) ...[
            if (i > 0) const Divider(height: 1),
            if (dayView.items[i].isCheck)
              CheckboxListTile(
                key: ServantNotebookScreenKeys.itemTileFor(
                  dayView.items[i].key,
                ),
                secondary: Icon(
                  NotebookItemCatalog.iconFor(dayView.items[i].key),
                ),
                title: Text(NotebookItemCatalog.labelFor(dayView.items[i].key)),
                value: dayView.items[i].isCompleted,
                onChanged: dayView.editable
                    ? (checked) => onMarkItem(
                        dayView.items[i].key,
                        checked == true ? 1 : 0,
                      )
                    : null,
              )
            else
              ListTile(
                key: ServantNotebookScreenKeys.itemTileFor(
                  dayView.items[i].key,
                ),
                leading: Icon(
                  NotebookItemCatalog.iconFor(dayView.items[i].key),
                ),
                title: Text(NotebookItemCatalog.labelFor(dayView.items[i].key)),
                subtitle: Text(
                  '${dayView.items[i].value} من ${dayView.items[i].target}',
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      key: ServantNotebookDayCardKeys.decrementFor(
                        dayView.items[i].key,
                      ),
                      tooltip: 'إنقاص',
                      icon: const Icon(Symbols.remove),
                      onPressed: dayView.editable && dayView.items[i].value > 0
                          ? () => onMarkItem(
                              dayView.items[i].key,
                              dayView.items[i].value - 1,
                            )
                          : null,
                    ),
                    Text('${dayView.items[i].value}'),
                    IconButton(
                      key: ServantNotebookDayCardKeys.incrementFor(
                        dayView.items[i].key,
                      ),
                      tooltip: 'زيادة',
                      icon: const Icon(Symbols.add),
                      onPressed:
                          dayView.editable &&
                              dayView.items[i].value < dayView.items[i].target
                          ? () => onMarkItem(
                              dayView.items[i].key,
                              dayView.items[i].value + 1,
                            )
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
