import 'package:material_ui/material_ui.dart';

/// A decision button's label, with a spinner in front of it while that
/// decision is on its way.
class ServantProgressButtonLabel extends StatelessWidget {
  static const double _progressSize = 16;
  static const double _progressStrokeWidth = 2;
  static const String _progressSemanticLabel = 'جاري التنفيذ';

  final String label;
  final bool isInProgress;

  /// Null wraps as far as the label needs.
  final int? maxLines;

  /// The spinner's key.
  final Key progressKey;

  /// The spinner's colour; the theme's when null.
  final Color? progressColor;

  const ServantProgressButtonLabel({
    required this.label,
    required this.isInProgress,
    required this.progressKey,
    this.maxLines = 1,
    this.progressColor,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        if (isInProgress)
          SizedBox.square(
            dimension: _progressSize,
            child: CircularProgressIndicator(
              key: progressKey,
              strokeWidth: _progressStrokeWidth,
              color: progressColor,
              semanticsLabel: _progressSemanticLabel,
            ),
          ),
        Flexible(
          child: Text(
            label,
            textAlign: TextAlign.center,
            maxLines: maxLines,
            overflow: maxLines == null ? null : TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
