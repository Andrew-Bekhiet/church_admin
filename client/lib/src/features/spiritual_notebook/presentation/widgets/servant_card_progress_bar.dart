import 'package:material_ui/material_ui.dart';

/// A progress bar on one of the app's cards.
///
/// The theme paints cards in `primaryContainer`, the same tan as `primary`,
/// the bar's default fill: the fill would vanish into the card and only the
/// track would show. The fill takes the card's on-colour and the track the
/// light `primaryFixed`, the same in light and dark.
class ServantCardProgressBar extends StatelessWidget {
  static const double _height = 8;

  /// From 0 (empty) to 1 (full).
  final double value;

  const ServantCardProgressBar({required this.value, super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);

    return LinearProgressIndicator(
      value: value,
      minHeight: _height,
      borderRadius: BorderRadius.circular(_height),
      color: colorScheme.onPrimaryContainer,
      backgroundColor: colorScheme.primaryFixed,
    );
  }
}
