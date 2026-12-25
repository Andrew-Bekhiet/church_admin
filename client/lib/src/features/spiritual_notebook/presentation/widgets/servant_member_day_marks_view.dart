import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class ServantMemberDayMarksView extends StatelessWidget {
  final DayView dayView;

  /// They say whether a rule that raised a target is a class's or a service's.
  final List<CoreCohort> knownCohorts;

  const ServantMemberDayMarksView({
    required this.dayView,
    required this.knownCohorts,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsetsDirectional.only(
        start: 16,
        end: 16,
        bottom: 24,
      ),
      children: [
        Text(
          'علامات يوم ${dayView.day.leftToRightDate}',
          key: ServantMemberDayMarksViewKeys.title,
          style: TextTheme.of(context).titleLarge,
        ),
        const SizedBox(height: 12),
        for (final item in dayView.items)
          ListTile(
            leading: Icon(
              item.reading == null
                  ? NotebookItemCatalog.iconFor(item.key)
                  : Symbols.menu_book,
            ),
            title: Text(
              item.name,
              key: ServantMemberDayMarksViewKeys.itemNameFor(item.key),
            ),
            subtitle: switch (item.raisedInWords(known: knownCohorts)) {
              final raised? => Text(
                raised,
                key: ServantMemberDayMarksViewKeys.itemRaisedFor(item.key),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              null => null,
            },
            trailing: Text(
              '${item.value.inArabicDigits} / ${item.target.inArabicDigits}',
            ),
          ),
      ],
    );
  }
}

abstract final class ServantMemberDayMarksViewKeys extends WidgetKeys {
  static const Key title = ValueKey((ServantMemberDayMarksViewKeys, #title));
  static Key itemNameFor(String itemKey) =>
      ValueKey((ServantMemberDayMarksViewKeys, #itemNameFor, itemKey));
  static Key itemRaisedFor(String itemKey) =>
      ValueKey((ServantMemberDayMarksViewKeys, #itemRaisedFor, itemKey));
}
