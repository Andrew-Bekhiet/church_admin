import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/day_item_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/notebook_item_catalog.dart';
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
  Widget build(BuildContext context) {
    final texts = Translations.of(context);

    return ListTile(
      leading: Icon(
        item.reading == null && item.verses == null
            ? NotebookItemCatalog.iconFor(item.key)
            : Symbols.menu_book,
      ),
      title: Text(
        item.nameIn(texts),
        key: MemberDayMarkRowKeys.nameFor(item.key),
      ),
      subtitle: switch (item.raisedIn(
        texts,
        known: knownCohorts,
      )) {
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
}

abstract final class MemberDayMarkRowKeys extends WidgetKeys {
  static Key nameFor(String itemKey) =>
      ValueKey((MemberDayMarkRowKeys, #nameFor, itemKey));
  static Key raisedFor(String itemKey) =>
      ValueKey((MemberDayMarkRowKeys, #raisedFor, itemKey));
}
