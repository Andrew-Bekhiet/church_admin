import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

/// A prayer button's name and, below it, who put it in the day. Both take
/// the button's own colour.
class ServantPrayerLabel extends StatelessWidget {
  final ServantPrayer prayer;

  const ServantPrayerLabel({required this.prayer, super.key});

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(prayer.label, key: ServantPrayerButtonsKeys.labelFor(prayer.id)),
      if (prayer.note case final note?)
        Text(
          note,
          key: ServantPrayerButtonsKeys.noteFor(prayer.id),
          style: TextStyle(
            fontSize: TextTheme.of(context).labelSmall?.fontSize,
          ),
        ),
    ],
  );
}
