import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:material_ui/material_ui.dart';

class MarkerClusterBadge extends StatelessWidget {
  final int count;

  const MarkerClusterBadge({required this.count, super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);

    return DecoratedBox(
      decoration: ShapeDecoration(
        shape: CircleBorder(
          side: BorderSide(color: colorScheme.onPrimary, width: 2),
        ),
        color: colorScheme.primary,
        shadows: kElevationToShadow[2],
      ),
      child: Center(
        child: Text(
          count.toString(),
          key: MarkerClusterBadgeKeys.count,
          style: TextTheme.of(
            context,
          ).labelLarge?.copyWith(color: colorScheme.onPrimary),
        ),
      ),
    );
  }
}

abstract final class MarkerClusterBadgeKeys extends WidgetKeys {
  static const Key count = ValueKey((MarkerClusterBadgeKeys, #count));
}
