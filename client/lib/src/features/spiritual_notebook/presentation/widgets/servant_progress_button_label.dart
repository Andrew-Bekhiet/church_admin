import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_inline_progress.dart';
import 'package:material_ui/material_ui.dart';

/// A decision button's label, with a spinner while that decision is on its
/// way.
class ServantProgressButtonLabel extends StatelessWidget {
  final String label;
  final bool isInProgress;

  /// Null wraps as far as the label needs.
  final int? maxLines;

  /// The spinner's key.
  final Key progressKey;

  /// The spinner's colour; the theme's when null.
  final Color? progressColor;

  /// Whether the spinner takes the label's place, so that the button keeps
  /// its size; its padding is too narrow to hold a spinner beside the label.
  final bool keepsSize;

  const ServantProgressButtonLabel({
    required this.label,
    required this.isInProgress,
    required this.progressKey,
    this.maxLines = 1,
    this.progressColor,
    super.key,
  }) : keepsSize = false;

  const ServantProgressButtonLabel.keepingSize({
    required this.label,
    required this.isInProgress,
    required this.progressKey,
    this.progressColor,
    super.key,
  }) : maxLines = null,
       keepsSize = true;

  @override
  Widget build(BuildContext context) {
    final spinner = ServantInlineProgress(
      progressKey: progressKey,
      color: progressColor,
    );
    if (keepsSize) {
      return Stack(
        fit: StackFit.passthrough,
        children: [
          Visibility.maintain(visible: !isInProgress, child: Text(label)),
          if (isInProgress) Positioned.fill(child: Center(child: spinner)),
        ],
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        if (isInProgress) spinner,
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
