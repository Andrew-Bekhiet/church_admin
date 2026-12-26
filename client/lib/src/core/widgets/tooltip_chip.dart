import 'package:material_ui/material_ui.dart';

class TooltipChip extends StatelessWidget {
  final IconData icon;
  final String text;
  final String tooltip;
  final Duration tooltipShowDuration;
  final Key? textKey;

  const TooltipChip({
    required this.icon,
    required this.text,
    required this.tooltip,
    required this.tooltipShowDuration,
    this.textKey,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);

    return Tooltip(
      message: tooltip,
      triggerMode: .tap,
      showDuration: tooltipShowDuration,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: DecoratedBox(
        decoration: ShapeDecoration(
          shape: const StadiumBorder(),
          color: colorScheme.onSurface.withValues(alpha: 0.07),
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.only(
            start: 6,
            end: 9,
            top: 4,
            bottom: 4,
          ),
          child: Row(
            mainAxisSize: .min,
            spacing: 3,
            children: [
              Icon(icon, size: 14, color: colorScheme.onSurfaceVariant),
              Text(
                text,
                key: textKey,
                style: TextTheme.of(context).labelSmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  height: 1.1,
                ),
                maxLines: 1,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
