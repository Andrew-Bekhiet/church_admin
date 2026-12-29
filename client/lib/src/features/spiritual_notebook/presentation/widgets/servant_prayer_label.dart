import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/servant_prayer.dart';
import 'package:material_ui/material_ui.dart';

/// A prayer button's name and, below it, who put it in the day. Both take
/// the button's own colour, on one line each.
class ServantPrayerLabel extends StatelessWidget {
  final ServantPrayer prayer;

  const ServantPrayerLabel({required this.prayer, super.key});

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        prayer.label,
        key: ServantPrayerLabelKeys.labelFor(prayer.id),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      if (prayer.note case final note?)
        Text(
          note,
          key: ServantPrayerLabelKeys.noteFor(prayer.id),
          style: TextStyle(
            fontSize: TextTheme.of(context).labelSmall?.fontSize,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
    ],
  );
}

abstract final class ServantPrayerLabelKeys extends WidgetKeys {
  static Key labelFor(String id) =>
      ValueKey((ServantPrayerLabelKeys, #labelFor, id));
  static Key noteFor(String id) =>
      ValueKey((ServantPrayerLabelKeys, #noteFor, id));
}
