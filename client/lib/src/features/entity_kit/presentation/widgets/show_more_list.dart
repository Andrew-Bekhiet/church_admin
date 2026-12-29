import 'package:church_admin/src/core/domain/entity/viewable.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/viewable_object_card.dart';
import 'package:material_ui/material_ui.dart';

class ShowMoreList<T extends Viewable> extends StatelessWidget {
  final List<T> items;
  final int visibleItemsLimit;
  final void Function()? onLoadAll;

  const ShowMoreList({
    required this.items,
    this.visibleItemsLimit = 3,
    this.onLoadAll,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      children: [
        for (final item in items.take(visibleItemsLimit + 1))
          if (items.length >= visibleItemsLimit + 1 &&
              item == items[visibleItemsLimit])
            ExpansionTile(
              onExpansionChanged: (expanded) {
                if (!expanded) return;

                onLoadAll?.call();
              },
              title: Text(Translations.of(context).entityKit.showMore.title),
              children: [
                ViewableObjectCard(item),
                for (final o in items.skip(visibleItemsLimit + 1))
                  ViewableObjectCard(o),
              ],
            )
          else
            ViewableObjectCard(item),
      ],
    );
  }
}
