import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class MemberDayMarkRow extends StatelessWidget {
  final DayItem item;

  /// They say whether a rule that raised a target is a class's or a service's.
  final List<CoreCohort> knownCohorts;

  const MemberDayMarkRow({
    required this.item,
    required this.knownCohorts,
    super.key,
  });

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(
      item.reading == null && item.verses == null
          ? NotebookItemCatalog.iconFor(item.key)
          : Symbols.menu_book,
    ),
    title: Text(item.name, key: MemberDayMarkRowKeys.nameFor(item.key)),
    subtitle: switch (item.raisedInWords(known: knownCohorts)) {
      final raised? => Text(
        raised,
        key: MemberDayMarkRowKeys.raisedFor(item.key),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      null => null,
    },
    trailing: Text(
      '${item.value.inArabicDigits} / ${item.target.inArabicDigits}',
    ),
  );
}

abstract final class MemberDayMarkRowKeys extends WidgetKeys {
  static Key nameFor(String itemKey) =>
      ValueKey((MemberDayMarkRowKeys, #nameFor, itemKey));
  static Key raisedFor(String itemKey) =>
      ValueKey((MemberDayMarkRowKeys, #raisedFor, itemKey));
}
