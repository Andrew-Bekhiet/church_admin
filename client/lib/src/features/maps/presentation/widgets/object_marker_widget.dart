import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/features/data_entry/application/viewable_object_service.dart';
import 'package:church_admin/src/features/data_entry/domain/models/viewable.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tinycolor2/tinycolor2.dart';

class ObjectMarkerWidget extends StatelessWidget {
  static const int _focusedBrightening = 18;
  static const int _focusedSaturation = 8;

  final Viewable object;
  final bool isFocused;
  final bool enableTap;
  final VoidCallback? afterTap;

  const ObjectMarkerWidget({
    required this.object,
    required this.isFocused,
    this.enableTap = true,
    this.afterTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final objectColor = object.color ?? Theme.of(context).colorScheme.primary;

    final color = isFocused
        ? objectColor.brighten(_focusedBrightening).saturate(_focusedSaturation)
        : objectColor;

    final child = Stack(
      alignment: Alignment.center,
      children: [
        const Icon(
          Symbols.location_pin,
          size: 42,
          fill: 1,
          weight: 100,
          color: Colors.black45,
        ),
        Icon(
          Symbols.location_pin,
          size: 40,
          fill: 1,
          weight: 100,
          shadows: [
            if (!isFocused)
              Shadow(
                color: Colors.black.withValues(alpha: 0.1),
                offset: const Offset(4, 3),
                blurRadius: 3,
              )
            else
              Shadow(
                color: color.withValues(alpha: 0.35),
                blurRadius: 8,
              ),
          ],
          color: color,
        ),
      ],
    );

    if (!enableTap) return IgnorePointer(child: child);

    return GestureDetector(
      onTap: () {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(object.name),
            backgroundColor:
                object.color != null && object.color != Colors.transparent
                ? object.color?.withValues(alpha: 1)
                : null,
            action: SnackBarAction(
              label: 'فتح',
              onPressed: () {
                AnalyticsService.I.track(MapsMarkerDetailsOpen(object));
                ViewableObjectService.I.onTap(object);
              },
            ),
          ),
        );
        afterTap?.call();
      },
      child: child,
    );
  }
}
