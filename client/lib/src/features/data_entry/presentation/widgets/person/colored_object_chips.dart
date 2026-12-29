import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/data_entry/domain/models/viewable_with_id.dart';
import 'package:derived_colors/derived_colors.dart';
import 'package:material_ui/material_ui.dart';

class ColoredObjectChips<T extends ViewableWithID> extends StatelessWidget {
  final Iterable<T> objects;
  final String emptyText;

  const ColoredObjectChips({
    required this.objects,
    required this.emptyText,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    if (objects.isEmpty) {
      return Text(emptyText, key: ColoredObjectChipsKeys.empty);
    }

    final labelStyle = TextTheme.of(context).labelSmall;

    return Wrap(
      spacing: 3,
      children: [
        for (final object in objects)
          Chip(
            side: BorderSide(
              color:
                  object.color?.findInvert() ??
                  labelStyle?.color ??
                  ColorScheme.of(context).onSurface,
            ),
            label: Text(
              object.name,
              key: ColoredObjectChipsKeys.nameFor(object.id),
              style: labelStyle?.copyWith(color: object.color?.findInvert()),
            ),
            color: WidgetStateProperty.all(object.color),
          ),
      ],
    );
  }
}

abstract final class ColoredObjectChipsKeys extends WidgetKeys {
  static const Key empty = ValueKey((ColoredObjectChipsKeys, #empty));
  static Key nameFor(String id) =>
      ValueKey((ColoredObjectChipsKeys, #nameFor, id));
}
