import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:material_ui/material_ui.dart';

/// The small spinner of an action on its way, in or beside its control.
class ServantInlineProgress extends StatelessWidget {
  static const double defaultDimension = 16;
  static const double _strokeWidth = 2;
  static const double _stillArc = 0.75;

  /// The spinner's key.
  final Key progressKey;

  /// The size of what it stands in the place of.
  final double dimension;

  /// The theme's when null.
  final Color? color;

  /// Stands still while the phone asks for less motion: for a spinner whose
  /// words beside it already say what runs.
  final bool isStillWithoutMotion;

  const ServantInlineProgress({
    required this.progressKey,
    this.dimension = defaultDimension,
    this.isStillWithoutMotion = false,
    this.color,
    super.key,
  });

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: dimension,
    child: CircularProgressIndicator(
      key: progressKey,
      value: isStillWithoutMotion && MediaQuery.disableAnimationsOf(context)
          ? _stillArc
          : null,
      strokeWidth: _strokeWidth,
      color: color,
      semanticsLabel: Translations.of(
        context,
      ).notebook.progressButton.inProgress,
    ),
  );
}
