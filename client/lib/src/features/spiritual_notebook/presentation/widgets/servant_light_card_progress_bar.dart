import 'package:material_ui/material_ui.dart';

/// A progress bar on the light card (`surfaceContainerLowest`).
///
/// `ServantCardProgressBar`'s fill is meant for the tan card and vanishes
/// on the dark theme's light card. This one fills in `onSurfaceVariant` on
/// a `surfaceContainerHighest` track: 3:1 from each other and from the
/// light card, in both themes.
class ServantLightCardProgressBar extends StatelessWidget {
  /// From 0 (empty) to 1 (full).
  final double value;
  final double height;

  const ServantLightCardProgressBar({
    required this.value,
    this.height = 8,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);

    return LinearProgressIndicator(
      value: value,
      minHeight: height,
      borderRadius: BorderRadius.circular(height),
      color: colorScheme.onSurfaceVariant,
      backgroundColor: colorScheme.surfaceContainerHighest,
    );
  }
}
